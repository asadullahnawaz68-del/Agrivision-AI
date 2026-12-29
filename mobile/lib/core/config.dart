import 'package:flutter/foundation.dart';

/// Values given at build time: `flutter run --dart-define=API_URL=https://...`.
/// Nothing secret may be put here, because anyone can read it from the APK.
abstract final class AppConfig {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue:
        'http://10.0.2.2:8080', // the computer, seen from the Android emulator
  );

  /// Set to 10.0.2.2 to use the Firebase emulator on the computer.
  static const authEmulatorHost = String.fromEnvironment('AUTH_EMULATOR_HOST');

  /// Raise this when the terms change. Every user is then asked to accept them again.
  static const termsVersion = '1.1';

  /// NFR-05: a release build must never talk to a server without HTTPS.
  static void check() {
    if (kReleaseMode &&
        (!apiUrl.startsWith('https://') || authEmulatorHost.isNotEmpty)) {
      throw StateError(
        'Release builds need an https API_URL and no emulator. See docs/SETUP.md.',
      );
    }
  }
}
