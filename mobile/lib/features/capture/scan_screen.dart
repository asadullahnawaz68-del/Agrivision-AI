import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/common.dart';
import 'camera_permission.dart';
import 'camera_screen.dart';
import 'photo_actions.dart';

/// PID17 (IC-01): explains why the camera is needed before Android asks.
/// With the permission it goes straight to the camera.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with WidgetsBindingObserver {
  CameraAccess? _access;

  CameraPermission get _permission => ref.read(cameraPermissionProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The user may come back from the phone settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final granted = await _permission.isGranted();
    if (!mounted) return;
    setState(() {
      if (granted) {
        _access = CameraAccess.granted;
      } else if (_access == null || _access == CameraAccess.granted) {
        _access = CameraAccess.notAsked;
      }
    });
  }

  Future<void> _allow() async {
    final access = await _permission.request();
    if (mounted) setState(() => _access = access);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_access == null) return const Scaffold();
    if (_access == CameraAccess.granted) return const CameraScreen();
    final blocked = _access == CameraAccess.blocked;
    return AppPage(
      title: t.scanLeaf,
      buttons: [
        blocked
            ? FilledButton(
                onPressed: _permission.openPhoneSettings,
                child: Text(t.openPhoneSettings),
              )
            : BusyButton(label: t.cameraAllow, onPressed: _allow),
        BusyButton(
          label: t.chooseFromGallery,
          outlined: true,
          onPressed: () => pickFromGallery(context, ref),
        ),
        TextButton(onPressed: () => context.pop(), child: Text(t.notNow)),
      ],
      children: [
        const IconHero(Icons.photo_camera),
        Text(t.cameraWhyTitle, style: context.text.headlineSmall),
        const SizedBox(height: 8),
        Text(blocked ? t.cameraBlocked : t.cameraWhyText),
      ],
    );
  }
}
