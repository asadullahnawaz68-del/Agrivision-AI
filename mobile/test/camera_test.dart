// TID10: the camera itself. The plugin keeps one camera for the whole app, like the real one.
import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

class FakeCameras extends CameraPlatform {
  final _ready = StreamController<CameraInitializedEvent>.broadcast();
  int created = 0;
  int closed = 0;
  int _newest = 0;
  bool broken = false;

  @override
  Future<List<CameraDescription>> availableCameras() async => const [
    CameraDescription(
      name: 'back',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
    ),
  ];

  @override
  Future<int> createCameraWithSettings(
    CameraDescription cameraDescription,
    MediaSettings mediaSettings,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    created++;
    return ++_newest;
  }

  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    // What camera_android_camerax does when a second camera was made in the meantime.
    if (broken || cameraId != _newest) throw TypeError();
    _ready.add(
      CameraInitializedEvent(
        cameraId,
        1920,
        1080,
        ExposureMode.auto,
        true,
        FocusMode.auto,
        true,
      ),
    );
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      _ready.stream.where((event) => event.cameraId == cameraId);
  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) =>
      StreamController<CameraErrorEvent>.broadcast().stream;
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream.empty();
  @override
  Future<void> setFlashMode(int cameraId, FlashMode mode) async {}
  @override
  Widget buildPreview(int cameraId) => Text('preview $cameraId');
  @override
  Future<void> dispose(int cameraId) async => closed++;
}

void main() {
  late FakeCameras cameras;
  setUp(() => CameraPlatform.instance = cameras = FakeCameras());

  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void lifecycle(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);

  Future<void> openCamera(WidgetTester tester, TestPhone phone) async {
    phone.camera.granted = true;
    await phone.skipFirstLaunch(guest: true);
    await phone.open(tester);
    await tester.tap(find.text('Open camera'));
    // Until the camera is being opened, but not yet ready.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
  }

  testPhone('coming back while the camera opens does not open it twice', (
    tester,
    phone,
  ) async {
    await openCamera(tester, phone);
    // Android sends this after its own permission question.
    lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await wait(tester);
    expect(find.text('preview 1'), findsOneWidget);
    expect(cameras.created, 1);

    // Another app, and back: the old camera is closed and a new one opens.
    lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await wait(tester);
    expect(find.text('preview 2'), findsOneWidget);
    expect(cameras.closed, 1);
  });

  testPhone('leaving while the camera opens, and opening it again', (
    tester,
    phone,
  ) async {
    await openCamera(tester, phone);
    await tester.binding.handlePopRoute();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Open camera'));
    await wait(tester);
    await wait(tester);
    expect(find.textContaining('preview'), findsOneWidget);
    expect(cameras.closed, cameras.created - 1);
  });

  testPhone('an error of the plugin gives a message and another try', (
    tester,
    phone,
  ) async {
    cameras.broken = true;
    await openCamera(tester, phone);
    await wait(tester);
    expect(find.textContaining('camera could not open'), findsOneWidget);

    cameras.broken = false;
    await tester.tap(find.text('Try again'));
    await wait(tester);
    expect(find.textContaining('preview'), findsOneWidget);
  });
}
