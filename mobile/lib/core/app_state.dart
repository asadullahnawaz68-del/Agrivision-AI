import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/api_client.dart';
import '../data/auth_gateway.dart';
import '../data/database.dart';
import 'config.dart';
import 'providers.dart';

/// Who is using the app.
sealed class Session {
  const Session();
}

class SignedOut extends Session {
  const SignedOut();
}

/// AM-03: exists on this phone only and is never sent to the server.
class GuestSession extends Session {
  const GuestSession(this.deviceId);
  final String deviceId;
}

class SignedIn extends Session {
  const SignedIn(this.profile);
  final UserProfile profile;
}

/// What the app remembers between launches. The router uses it to choose the screen.
class AppState {
  const AppState({
    this.language,
    this.onboardingSeen = false,
    this.termsAccepted = false,
    this.session = const SignedOut(),
  });

  /// `ur` or `en`. Null until the user has chosen.
  final String? language;
  final bool onboardingSeen;
  final bool termsAccepted;
  final Session session;

  AppState copyWith({
    String? language,
    bool? onboardingSeen,
    bool? termsAccepted,
    Session? session,
  }) => AppState(
    language: language ?? this.language,
    onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    session: session ?? this.session,
  );
}

final appStateProvider = AsyncNotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);

class AppStateNotifier extends AsyncNotifier<AppState> {
  static const _language = 'language';
  static const _onboarding = 'onboarding_seen';
  static const _guest = 'guest_device_id';
  static const _profile = 'profile';

  AppDatabase get _db => ref.read(databaseProvider);
  AuthGateway get _auth => ref.read(authGatewayProvider);
  ApiClient get _api => ref.read(apiProvider);
  AppState get _now => state.requireValue;

  @override
  Future<AppState> build() async {
    final saved = await _db.readSettings();
    final consent = await _db.consentFor(AppConfig.termsVersion);
    final profile = saved[_profile];
    final guest = saved[_guest];
    final session = profile != null
        ? SignedIn(
            UserProfile.fromJson(jsonDecode(profile) as Map<String, dynamic>),
          )
        : guest != null
        ? GuestSession(guest)
        : const SignedOut();
    return AppState(
      language: saved[_language],
      onboardingSeen: saved[_onboarding] == 'true',
      termsAccepted: consent != null,
      session: session,
    );
  }

  Future<void> setLanguage(String language) async {
    await _db.writeSetting(_language, language);
    state = AsyncData(_now.copyWith(language: language));
    if (_now.session is SignedIn) {
      try {
        await updateProfile({'language': language});
      } on ApiFailure {
        // Offline. refreshProfile sends it at the next start.
      } on AuthFailure {
        // Same.
      }
    }
  }

  Future<void> finishOnboarding() async {
    await _db.writeSetting(_onboarding, 'true');
    state = AsyncData(_now.copyWith(onboardingSeen: true));
  }

  Future<void> acceptTerms({required bool sharePhotos}) async {
    await _db.saveConsent(
      Consent(
        termsVersion: AppConfig.termsVersion,
        acceptedAt: DateTime.now(),
        sharePhotos: sharePhotos,
        synced: false,
      ),
    );
    state = AsyncData(_now.copyWith(termsAccepted: true));
    await _syncConsent();
  }

  Future<void> continueAsGuest() async {
    final id = const Uuid().v4();
    await _db.writeSetting(_guest, id);
    state = AsyncData(_now.copyWith(session: GuestSession(id)));
  }

  /// AM-01: creates the profile after the phone or email was verified.
  Future<void> register(String name) async {
    try {
      await _enter(await _api.register(name.trim(), _now.language ?? 'ur'));
    } on ApiFailure catch (e) {
      if (e.code != 'already_registered') rethrow;
      // The person just proved that the phone or email is theirs, for example when the first
      // answer of the server was lost. So their account opens.
      try {
        await openProfile();
      } on ApiFailure catch (own) {
        if (own.code != 'profile_not_found') rethrow;
        // Do not stay half signed in to an account that belongs to someone else.
        await _auth.signOut();
        throw e;
      }
    }
  }

  /// AM-02: opens the profile of the person who just signed in to Firebase.
  Future<void> openProfile() async {
    try {
      await _enter(await _api.me());
    } on ApiFailure catch (e) {
      // `profile_not_found` is fine: the app asks for the name and calls [register].
      if (e.code == 'account_deactivated') await _auth.signOut();
      rethrow;
    }
  }

  /// At start-up the saved profile is used, so the app opens without internet. This checks
  /// it when there is a connection.
  Future<void> refreshProfile() async {
    if (_now.session is! SignedIn) return;
    try {
      await _enter(await _api.me());
      final language = _now.language;
      if (_now.session case SignedIn(:final profile)
          when language != null && profile.language != language) {
        await updateProfile({'language': language});
      }
    } on ApiFailure catch (e) {
      const ended = {'invalid_token', 'missing_token', 'account_deactivated'};
      if (ended.contains(e.code) || e.code == 'profile_not_found') {
        await logOut();
      }
    } on AuthFailure catch (e) {
      // For example offline. A deleted or disabled account is caught by the API above.
      if (e.error == AuthError.deactivated) await logOut();
    }
  }

  /// AM-05: saves on the server first, so that the phone never shows a change that is lost.
  Future<void> updateProfile(Map<String, dynamic> changes) async {
    final profile = await _api.updateProfile(changes);
    await _db.writeSetting(_profile, jsonEncode(profile.toJson()));
    state = AsyncData(_now.copyWith(session: SignedIn(profile)));
  }

  /// AM-06: deletes the account on the server, then everything of this user on the phone.
  Future<void> deleteAccount() async {
    final session = _now.session;
    if (session is! SignedIn) return;
    await _api.deleteAccount();
    for (final photo in await _db.deleteScans(session.profile.id)) {
      try {
        await File(photo).delete();
      } on FileSystemException {
        // Already gone.
      }
    }
    await logOut();
  }

  Future<void> logOut() async {
    // Clear the phone first, so that log-out also works without internet.
    await _keepToken(null);
    await _db.writeSetting(_profile, null);
    await _db.writeSetting(_guest, null);
    await _db.setConsentSynced(AppConfig.termsVersion, false);
    await _auth.signOut();
    state = AsyncData(_now.copyWith(session: const SignedOut()));
  }

  Future<void> _enter(UserProfile profile) async {
    final token = await _auth.idToken();
    if (token != null) await _keepToken(token);
    await _db.writeSetting(_profile, jsonEncode(profile.toJson()));
    await _db.writeSetting(_guest, null);
    state = AsyncData(_now.copyWith(session: SignedIn(profile)));
    await _syncConsent();
  }

  /// Some phones cannot use their secure storage. That must not stop a log-in or a log-out:
  /// Firebase has the session, and requests ask Firebase for the token.
  Future<void> _keepToken(String? token) async {
    final store = ref.read(tokenStoreProvider);
    try {
      await (token == null ? store.clear() : store.save(token));
    } on Exception {
      // Nothing to do: see above.
    }
  }

  /// Sends the accepted terms once. If it fails, the next start tries again.
  Future<void> _syncConsent() async {
    final consent = await _db.consentFor(AppConfig.termsVersion);
    if (_now.session is! SignedIn || consent == null || consent.synced) return;
    try {
      await _api.sendConsent(
        termsVersion: consent.termsVersion,
        acceptedAt: consent.acceptedAt,
        sharePhotos: consent.sharePhotos,
      );
      await _db.setConsentSynced(consent.termsVersion, true);
    } on ApiFailure {
      // Tried again by refreshProfile at the next start.
    } on AuthFailure {
      // Same.
    }
  }
}
