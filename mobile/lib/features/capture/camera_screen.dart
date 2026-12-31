import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../analysis/crop_screen.dart';
import 'photo_actions.dart';

/// The camera plugin has one camera for the whole app, and it fails when it is opened or closed
/// while it is still opening. So every opening and closing waits for the one before, also for
/// that of a screen that was just left.
class CameraTurns {
  Future<void> _last = Future.value();

  Future<void> next(Future<void> Function() action) =>
      _last = _last.then((_) => action());
}

final cameraTurnsProvider = Provider((_) => CameraTurns());

/// PID18 (IC-01): the camera with a leaf frame and short tips. Opened by ScanScreen, which
/// makes sure that the permission was given.
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  late final CameraTurns _turns;
  CameraController? _camera;
  bool _inFront = true;
  bool _failed = false;
  bool _busy = false;
  bool _flash = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _turns = ref.read(cameraTurnsProvider);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _close(_camera);
    super.dispose();
  }

  /// Another app may need the camera while this one is in the background. Android also sends
  /// these two after its own permission question.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _inFront = false;
      final camera = _camera;
      setState(() => _camera = null);
      _close(camera);
    } else if (state == AppLifecycleState.resumed) {
      _inFront = true;
      _open();
    }
  }

  void _close(CameraController? camera) {
    if (camera != null) _turns.next(() => _release(camera));
  }

  static Future<void> _release(CameraController? camera) async {
    try {
      await camera?.dispose().timeout(const Duration(seconds: 5));
    } catch (_) {
      // It cannot be used any more, and the next opening starts from the beginning.
    }
  }

  Future<void> _open() => _turns.next(() async {
    if (!mounted || !_inFront || _camera != null) return;
    CameraController? camera;
    try {
      final all = await availableCameras();
      if (all.isEmpty) throw CameraException('none', 'No camera');
      camera = CameraController(
        all.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => all.first,
        ),
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await camera.initialize().timeout(const Duration(seconds: 15));
      await camera.setFlashMode(_flash ? FlashMode.torch : FlashMode.off);
      if (!mounted || !_inFront) return await _release(camera);
      setState(() {
        _camera = camera;
        _failed = false;
      });
    } catch (_) {
      // Not only CameraException: the plugin also throws errors of its own, for example when
      // another app takes the camera. The person can try again or use the gallery.
      await _release(camera);
      if (mounted) setState(() => _failed = true);
    }
  });

  void _tryAgain() {
    setState(() => _failed = false);
    _open();
  }

  Future<void> _take() => _run((camera) async {
    final file = await camera.takePicture();
    final photo = await file.readAsBytes();
    if (mounted) await openPreview(context, photo);
  });

  Future<void> _toggleFlash() => _run((camera) async {
    await camera.setFlashMode(_flash ? FlashMode.off : FlashMode.torch);
    if (mounted) setState(() => _flash = !_flash);
  });

  Future<void> _focus(Offset point) => _run((camera) async {
    if (!camera.value.focusPointSupported) return;
    await camera.setFocusPoint(point);
  });

  Future<void> _run(Future<void> Function(CameraController) action) async {
    final camera = _camera;
    if (camera == null || _busy) return;
    setState(() => _busy = true);
    try {
      await action(camera);
    } catch (_) {
      // The same as in _open.
      if (mounted) context.showMessage(context.t.cameraError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final camera = _camera;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: t.close,
          onPressed: () => context.pop(),
        ),
        title: const CropChip(),
        actions: [
          IconButton(
            icon: Icon(_flash ? Icons.flash_on : Icons.flash_off),
            tooltip: t.flash,
            onPressed: _toggleFlash,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _failed
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 16,
                          children: [
                            Text(
                              t.cameraError,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                            FilledButton(
                              onPressed: _tryAgain,
                              child: Text(t.tryAgain),
                            ),
                          ],
                        ),
                      ),
                    )
                  : camera == null
                  ? const Center(child: CircularProgressIndicator())
                  : Center(
                      child: CameraPreview(
                        camera,
                        child: LayoutBuilder(
                          builder: (context, size) => GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapUp: (tap) => _focus(
                              Offset(
                                tap.localPosition.dx / size.maxWidth,
                                tap.localPosition.dy / size.maxHeight,
                              ),
                            ),
                            child: const LeafFrame(),
                          ),
                        ),
                      ),
                    ),
            ),
            const CameraTips(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _busy
                          ? null
                          : () => pickFromGallery(context, ref),
                      icon: const Icon(Icons.photo_library),
                      label: Text(t.gallery),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: t.takePhoto,
                    child: InkResponse(
                      onTap: camera == null || _busy ? null : _take,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: _busy ? Colors.white54 : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.green, width: 5),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.push('/home/photo-guide'),
                      icon: const Icon(Icons.help),
                      label: Text(t.photoGuide),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CameraTips extends StatelessWidget {
  const CameraTips({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (icon, tip) in [
            (Icons.eco, t.tipOneLeaf),
            (Icons.wb_sunny, t.tipDaylight),
            (Icons.wallpaper, t.tipBackground),
          ])
            Chip(avatar: Icon(icon), label: Text(tip)),
        ],
      ),
    );
  }
}

/// The dashed frame that the leaf should fill.
class LeafFrame extends StatelessWidget {
  const LeafFrame({super.key});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _FramePainter(), child: const SizedBox.expand());
}

class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * 0.8,
        height: size.height * 0.75,
      ),
      const Radius.circular(24),
    );
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    for (final line in (Path()..addRRect(frame)).computeMetrics()) {
      for (var start = 0.0; start < line.length; start += 24) {
        canvas.drawPath(line.extractPath(start, start + 14), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => false;
}
