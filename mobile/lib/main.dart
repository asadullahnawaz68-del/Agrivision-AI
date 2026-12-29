import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config.dart';
import 'core/providers.dart';
import 'data/auth_gateway.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.check();
  final auth = await _startFirebase();
  runApp(
    ProviderScope(
      overrides: [authGatewayProvider.overrideWithValue(auth)],
      child: const AgriVisionApp(),
    ),
  );
}

/// Without android/app/google-services.json the app still runs, in guest mode only.
Future<AuthGateway> _startFirebase() async {
  try {
    await Firebase.initializeApp();
  } on Exception catch (e) {
    debugPrint('Firebase is not configured, accounts are off: $e');
    return const NoAuthGateway();
  }

  final crashes = FirebaseCrashlytics.instance;
  await crashes.setCrashlyticsCollectionEnabled(kReleaseMode);
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    crashes.recordFlutterFatalError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    crashes.recordError(error, stack, fatal: true);
    return true;
  };

  if (AppConfig.authEmulatorHost.isNotEmpty) {
    await FirebaseAuth.instance.useAuthEmulator(
      AppConfig.authEmulatorHost,
      9099,
    );
  } else {
    // S1-02: only our own app may use the Firebase project.
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? const AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
    );
  }
  return FirebaseAuthGateway(FirebaseAuth.instance);
}
