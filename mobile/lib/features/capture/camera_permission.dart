import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart' as handler;

enum CameraAccess { granted, notAsked, blocked }

/// Wraps the permission plugin, so that tests can choose the answer.
class CameraPermission {
  const CameraPermission();

  Future<bool> isGranted() => handler.Permission.camera.isGranted;

  Future<CameraAccess> request() async {
    final status = await handler.Permission.camera.request();
    if (status.isGranted) return CameraAccess.granted;
    return status.isPermanentlyDenied || status.isRestricted
        ? CameraAccess.blocked
        : CameraAccess.notAsked;
  }

  Future<void> openPhoneSettings() => handler.openAppSettings();
}

final cameraPermissionProvider = Provider((ref) => const CameraPermission());
