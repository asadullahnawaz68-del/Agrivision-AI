// TID10 (permission), TID11 (gallery) and the screens of TID12 to TID16.
import 'dart:typed_data';

import 'package:agrivision/features/capture/camera_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:leaf_checks/leaf_checks.dart';

import 'support/fakes.dart';

Uint8List photo(int width, int height) => img.encodeJpg(
  img.Image(width: width, height: height)..clear(img.ColorRgb8(60, 140, 60)),
);

void main() {
  /// The photo is prepared in another isolate, which needs real time.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsOneWidget);
  }

  Future<void> choosePhoto(WidgetTester tester, TestPhone phone) async {
    phone.galleryPhoto = photo(1024, 768);
    await phone.skipFirstLaunch(guest: true);
    await phone.open(tester);
    await tester.tap(find.text('Choose from gallery'));
    await waitFor(tester, find.text('Use photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use photo'));
    await waitFor(tester, find.text('Photo check'));
    await tester.pumpAndSettle();
  }

  testPhone('TID10: the reason is shown before the camera permission', (
    tester,
    phone,
  ) async {
    phone.camera.answer = CameraAccess.blocked;
    await phone.skipFirstLaunch(guest: true);
    await phone.open(tester);
    await tester.tap(find.text('Open camera'));
    await tester.pumpAndSettle();
    expect(find.textContaining('needs your camera'), findsOneWidget);

    await tester.tap(find.text('Allow camera'));
    await tester.pumpAndSettle();
    expect(find.text('Open phone settings'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Assalam-o-Alaikum!'), findsOneWidget);
  });

  testPhone('TID11: a very small photo is refused', (tester, phone) async {
    phone.galleryPhoto = photo(120, 90);
    await phone.skipFirstLaunch(guest: true);
    await phone.open(tester);
    await tester.tap(find.text('Choose from gallery'));
    await waitFor(tester, find.textContaining('photo is too small'));
    expect(find.text('Use photo'), findsNothing);
  });

  for (final (problem, title, tip) in [
    (
      QualityProblem.blurry,
      'Photo is too blurry',
      'Hold the phone steady with both hands',
    ),
    (QualityProblem.tooDark, 'Photo is too dark', 'Turn on the flash'),
    (
      QualityProblem.tooBright,
      'Photo is too bright',
      'Move the leaf into the shade',
    ),
  ]) {
    testPhone('TID12, TID13: ${problem.name} gives its own advice', (
      tester,
      phone,
    ) async {
      phone.decision = PoorQuality(problem);
      await choosePhoto(tester, phone);
      expect(find.text(title), findsOneWidget);
      expect(find.text(tip), findsOneWidget);
      expect(find.text('Choose another photo'), findsOneWidget);
      await tester.tap(find.text('Retake'));
      await tester.pumpAndSettle();
      expect(find.text('Scan a leaf'), findsOneWidget);
      expect(await phone.db.select(phone.db.scans).get(), isEmpty);
    });
  }

  testPhone('TID14, TID15: the supported crops are listed', (
    tester,
    phone,
  ) async {
    phone.decision = const NotSupportedLeaf();
    await choosePhoto(tester, phone);
    expect(find.text('This is not a supported leaf'), findsOneWidget);
    for (final crop in ['Wheat', 'Rice', 'Cotton']) {
      expect(find.text(crop), findsOneWidget);
    }
    expect(find.text('Maize'), findsNothing);
  });

  testPhone('TID16, TID3: an accepted leaf is saved on the phone only', (
    tester,
    phone,
  ) async {
    phone.decision = const LeafAccepted(cropId: 'wheat', confidence: 0.934);
    await choosePhoto(tester, phone);
    expect(find.text('Wheat, 93% sure'), findsOneWidget);
    expect(find.textContaining('Create a free account'), findsOneWidget);
    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('My scans'));
    await tester.pumpAndSettle();
    expect(find.text('Wheat'), findsOneWidget);
    expect(find.textContaining('Create a free account'), findsOneWidget);
    expect(phone.folder.listSync(), hasLength(1));
    expect(phone.server.requests, everyElement('GET /content/version'));
  });

  testPhone('without a model the app does not guess', (tester, phone) async {
    await choosePhoto(tester, phone);
    expect(find.text('The leaf check is not ready'), findsOneWidget);
    expect(phone.folder.listSync(), isEmpty);
  });
}
