import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:agrivision/app.dart';
import 'package:agrivision/core/app_state.dart';
import 'package:agrivision/core/config.dart';
import 'package:agrivision/core/providers.dart';
import 'package:agrivision/data/api_client.dart';
import 'package:agrivision/data/auth_gateway.dart';
import 'package:agrivision/data/database.dart';
import 'package:agrivision/data/token_store.dart';
import 'package:agrivision/features/analysis/analysis_controller.dart';
import 'package:agrivision/features/analysis/analysis_providers.dart';
import 'package:agrivision/features/capture/camera_permission.dart';
import 'package:agrivision/features/capture/photo_actions.dart';
import 'package:agrivision/widgets/common.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show PlatformException, rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:leaf_checks/leaf_checks.dart';

/// Firebase, in memory. The SMS code is always 123456, like a Firebase test number.
class FakeAuth implements AuthGateway {
  final passwords = <String, String>{};
  final resetsSent = <String>[];
  int codesSent = 0;
  int linksSent = 0;

  /// The error of the next SMS or email link. Null means that it is sent.
  AuthError? sendError;
  bool emailVerified = true;
  String? signedInAs;
  String? _pendingPhone;

  @override
  Future<void> sendCode(String phone, {void Function()? onAutoVerified}) async {
    if (sendError case final error?) throw AuthFailure(error);
    codesSent++;
    _pendingPhone = phone;
  }

  @override
  Future<void> verifyCode(String code) async {
    if (code != '123456') throw const AuthFailure(AuthError.wrongCode);
    signedInAs = _pendingPhone;
  }

  @override
  Future<void> createEmailAccount(String email, String password) async {
    if (passwords.containsKey(email)) {
      throw const AuthFailure(AuthError.alreadyRegistered);
    }
    passwords[email] = password;
    signedInAs = email;
    emailVerified = false;
  }

  @override
  Future<void> sendVerificationLink() async {
    if (sendError case final error?) throw AuthFailure(error);
    linksSent++;
  }

  @override
  Future<bool> isEmailVerified() async => emailVerified;

  @override
  Future<void> signInWithEmail(String email, String password) async {
    if (passwords[email] != password) {
      throw const AuthFailure(AuthError.credentials);
    }
    signedInAs = email;
  }

  @override
  Future<void> sendPasswordReset(String email) async => resetsSent.add(email);

  @override
  Future<String?> idToken() async => signedInAs;

  @override
  Future<void> signOut() async => signedInAs = null;
}

/// The API, in memory. The token is the phone or email itself.
class FakeServer {
  final users = <String, String>{};

  /// District, crops and language of the test user.
  final extras = <String, dynamic>{};

  /// The answer to POST /analyses. Null means that this server has no answer.
  Map<String, dynamic>? analysis;
  Completer<void>? analysisDelay;
  final consents = <String>[];
  final requests = <String>[];
  bool offline = false;

  Future<http.Response> handle(http.Request request) async {
    if (offline) throw const SocketException('offline');
    final path = request.url.path;
    requests.add('${request.method} $path');
    final contact = request.headers['Authorization']?.substring(7);
    final isJson =
        request.headers['Content-Type']?.startsWith('application/json') ??
        false;
    final body = !isJson
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;

    http.Response json(int status, Object data) =>
        http.Response(jsonEncode(data), status);
    http.Response fail(int status, String code) => json(status, {
      'error': {'code': code, 'message': code},
    });
    Object profile() => {
      'user_id': 'id-$contact',
      'name': users[contact],
      'email': contact,
      ...extras,
    };

    switch ('${request.method} $path') {
      case 'POST /accounts/check':
        return json(200, {
          'registered': users.containsKey(body['phone'] ?? body['email']),
        });
      case 'GET /content/version':
        return json(200, {'version': 0});
      case 'POST /analyses':
        await analysisDelay?.future;
        final answer = analysis;
        return answer == null ? fail(503, 'unexpected') : json(200, answer);
    }
    if (contact == null) return fail(401, 'missing_token');
    switch ('${request.method} $path') {
      case 'POST /users':
        if (users.containsKey(contact)) return fail(409, 'already_registered');
        users[contact] = body['name'] as String;
        return json(201, profile());
      case 'GET /users/me':
        return users.containsKey(contact)
            ? json(200, profile())
            : fail(404, 'profile_not_found');
      case 'PATCH /users/me':
        extras.addAll(body);
        users[contact] = body['name'] as String? ?? users[contact]!;
        return json(200, profile());
      case 'DELETE /users/me':
        users.remove(contact);
        return http.Response('', 204);
      case 'POST /consents':
        consents.add(contact);
        return http.Response('', 204);
    }
    return fail(404, 'unexpected');
  }
}

class FakeTokenStore implements TokenStore {
  String? token;
  bool broken = false;

  @override
  Future<void> save(String token) async {
    if (broken) throw PlatformException(code: 'Exception encountered');
    this.token = token;
  }

  @override
  Future<void> clear() async => token = null;
}

class FakePermission extends CameraPermission {
  bool granted = false;
  CameraAccess answer = CameraAccess.blocked;

  @override
  Future<bool> isGranted() async => granted;

  @override
  Future<CameraAccess> request() async => answer;
}

/// Use instead of testWidgets: a phone with a normal screen, closed after the test.
void testPhone(
  String description,
  Future<void> Function(WidgetTester tester, TestPhone phone) body,
) {
  testWidgets(description, (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // The moving pictures never settle, so the phone is set to show no animations.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    // A cached asset belongs to the clock of the previous test and would never arrive.
    rootBundle.clear();
    final phone = TestPhone();
    await body(tester, phone);
    // Close the app before the database, and let drift finish its clean-up timer.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await phone.dispose();
  });
}

/// The app with everything around it replaced. The database, router and screens are real.
class TestPhone {
  final db = AppDatabase(NativeDatabase.memory());
  final auth = FakeAuth();
  final server = FakeServer();
  final tokens = FakeTokenStore();
  final camera = FakePermission();
  final folder = Directory.systemTemp.createTempSync('agrivision_test');
  Uint8List? galleryPhoto;
  LeafPhotoDecision decision = const LeafModelMissing();

  /// By default the app has no detection model.
  DiseaseDetector detect = (_, _) async => null;

  /// Saves the first-launch steps as already done.
  Future<void> skipFirstLaunch({
    String language = 'en',
    bool guest = false,
  }) async {
    await db.writeSetting('language', language);
    await db.writeSetting('onboarding_seen', 'true');
    await db.saveConsent(
      Consent(
        termsVersion: AppConfig.termsVersion,
        acceptedAt: DateTime(2026, 11, 20),
        sharePhotos: false,
        synced: false,
      ),
    );
    if (guest) await db.writeSetting('guest_device_id', 'test-phone');
  }

  /// Starts the app. Calling it again is like closing and opening the app.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          authGatewayProvider.overrideWithValue(auth),
          tokenStoreProvider.overrideWithValue(tokens),
          apiProvider.overrideWithValue(
            ApiClient(
              baseUrl: 'https://api.test',
              token: auth.idToken,
              client: MockClient(server.handle),
              analysisTimeout: const Duration(seconds: 2),
            ),
          ),
          cameraPermissionProvider.overrideWithValue(camera),
          galleryProvider.overrideWithValue(() async => galleryPhoto),
          photoCheckerProvider.overrideWithValue((_) async => decision),
          diseaseDetectorProvider.overrideWithValue(
            (photo, crop) => detect(photo, crop),
          ),
          scanFolderProvider.overrideWith((_) async => folder),
        ],
        child: const AgriVisionApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> changeLanguage(WidgetTester tester, String language) async {
    final app = tester.element(find.byType(AgriVisionApp));
    await ProviderScope.containerOf(app)
        .read(appStateProvider.notifier)
        .setLanguage(language);
    await tester.pumpAndSettle();
  }

  Future<void> dispose() async {
    await db.close();
    folder.deleteSync(recursive: true);
  }
}

/// A plain green photo.
Uint8List photo(int width, int height) => img.encodeJpg(
  img.Image(width: width, height: height)..clear(img.ColorRgb8(60, 140, 60)),
);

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

/// Scrolls the page on top until [finder] is visible.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(AppPage).last,
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}
