import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leaf_checks/leaf_checks.dart';

import '../features/account/finish_screen.dart';
import '../features/account/log_in_screen.dart';
import '../features/account/otp_screen.dart';
import '../features/account/recover_screen.dart';
import '../features/account/sign_up_screen.dart';
import '../features/account/verify_email_screen.dart';
import '../features/analysis/analysis_screen.dart';
import '../features/analysis/crop_screen.dart';
import '../features/analysis/detection_screen.dart';
import '../features/analysis/disease_screen.dart';
import '../features/analysis/leaf_analysis.dart';
import '../features/capture/edit_photo_screen.dart';
import '../features/capture/photo_guide_screen.dart';
import '../features/capture/preview_screen.dart';
import '../features/capture/result_screen.dart';
import '../features/capture/scan_screen.dart';
import '../features/home/delete_account_screen.dart';
import '../features/home/diseases_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/profile_screen.dart';
import '../features/home/scans_screen.dart';
import '../features/home/settings_screen.dart';
import '../features/start/language_screen.dart';
import '../features/start/onboarding_screen.dart';
import '../features/start/splash_screen.dart';
import '../features/start/terms_screen.dart';
import '../features/start/welcome_screen.dart';
import 'app_state.dart';

typedef PhoneArgs = ({String phone, String? name});
typedef EmailArgs = ({String email, String? name});
typedef ResultArgs = ({Uint8List photo, LeafPhotoDecision decision});

const _accountPages = {
  '/sign-up',
  '/log-in',
  '/otp',
  '/verify-email',
  '/finish',
  '/recover',
};

/// Lets go_router keep photos and results in memory. Without it, go_router turns them into JSON
/// whenever the app state changes, for example the language, and the photo is lost.
class InMemoryExtras extends Codec<Object?, Object?> {
  /// More pages than this are never open at the same time.
  static const _limit = 12;
  final _kept = <String, Object>{};
  int _count = 0;

  @override
  late final encoder = _Convert(_keep);
  @override
  late final decoder = _Convert((id) => _kept[id]);

  Object? _keep(Object? extra) {
    if (extra == null) return null;
    for (final MapEntry(:key, :value) in _kept.entries) {
      if (identical(value, extra)) return key;
    }
    if (_kept.length == _limit) _kept.remove(_kept.keys.first);
    final id = '${_count++}';
    _kept[id] = extra;
    return id;
  }
}

class _Convert extends Converter<Object?, Object?> {
  const _Convert(this._function);
  final Object? Function(Object?) _function;

  @override
  Object? convert(Object? input) => _function(input);
}

/// The first-launch steps, in order: language, onboarding, terms, then the account.
/// A step cannot be skipped by opening a later page. Null means "stay here".
String? redirectFor(AppState? state, String location) {
  String? go(String page) => location == page ? null : page;

  if (state == null) return go('/');
  if (state.language == null) return go('/language');
  if (!state.onboardingSeen) return go('/onboarding');
  if (!state.termsAccepted) return go('/terms');
  return switch (state.session) {
    SignedOut() => _accountPages.contains(location) ? null : go('/welcome'),
    // A guest may open the account pages, to register.
    GuestSession() =>
      _accountPages.contains(location) || _isAppPage(location) ? null : '/home',
    SignedIn() => _isAppPage(location) ? null : '/home',
  };
}

const _photoPages = {
  '/preview',
  '/edit-photo',
  '/analysis',
  '/detection',
  '/result',
};

bool _isAppPage(String location) =>
    location.startsWith('/home') || _photoPages.contains(location);

/// The pages of the bar at the bottom fade, so that the bar itself seems to stay.
Page<void> _tabPage(GoRouterState state, Widget child) => CustomTransitionPage(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 220),
  transitionsBuilder: (_, animation, _, child) =>
      FadeTransition(opacity: animation, child: child),
);

final routerProvider = Provider<GoRouter>((ref) {
  final changed = ValueNotifier(0);
  ref.listen(appStateProvider, (_, _) => changed.value++);
  // Photos and phone numbers are passed in memory. They are gone when Android closed the
  // app in the background, and then the user starts again from the home screen.
  String? needsExtra(GoRouterState state) =>
      state.extra == null ? '/home' : null;

  String? signedInOnly() =>
      ref.read(appStateProvider).value?.session is SignedIn ? null : '/home';

  final router = GoRouter(
    refreshListenable: changed,
    extraCodec: InMemoryExtras(),
    redirect: (_, state) =>
        redirectFor(ref.read(appStateProvider).value, state.matchedLocation),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/language', builder: (_, _) => const LanguageScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => OnboardingScreen(
          onDone: ref.read(appStateProvider.notifier).finishOnboarding,
        ),
      ),
      GoRoute(path: '/terms', builder: (_, _) => const TermsScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/sign-up', builder: (_, _) => const SignUpScreen()),
      GoRoute(path: '/log-in', builder: (_, _) => const LogInScreen()),
      GoRoute(path: '/recover', builder: (_, _) => const RecoverScreen()),
      GoRoute(path: '/finish', builder: (_, _) => const FinishScreen()),
      GoRoute(
        path: '/otp',
        redirect: (_, state) => needsExtra(state),
        builder: (_, state) {
          final args = state.extra! as PhoneArgs;
          return OtpScreen(phone: args.phone, name: args.name);
        },
      ),
      GoRoute(
        path: '/verify-email',
        redirect: (_, state) => needsExtra(state),
        builder: (_, state) {
          final args = state.extra! as EmailArgs;
          return VerifyEmailScreen(email: args.email, name: args.name);
        },
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => const HomeScreen(),
        routes: [
          GoRoute(path: 'scan', builder: (_, _) => const ScanScreen()),
          GoRoute(
            path: 'scans',
            pageBuilder: (_, state) => _tabPage(state, const ScansScreen()),
          ),
          GoRoute(
            path: 'settings',
            pageBuilder: (_, state) => _tabPage(state, const SettingsScreen()),
          ),
          GoRoute(
            path: 'diseases',
            pageBuilder: (_, state) => _tabPage(
              state,
              DiseasesScreen(crop: state.uri.queryParameters['crop']),
            ),
          ),
          GoRoute(path: 'crop', builder: (_, _) => const CropScreen()),
          GoRoute(
            path: 'photo-guide',
            builder: (_, _) => const PhotoGuideScreen(),
          ),
          GoRoute(
            path: 'disease/:id',
            builder: (_, state) =>
                DiseaseScreen(diseaseId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'profile',
            redirect: (_, _) => signedInOnly(),
            builder: (_, _) => const ProfileScreen(),
          ),
          GoRoute(
            path: 'delete-account',
            redirect: (_, _) => signedInOnly(),
            builder: (_, _) => const DeleteAccountScreen(),
          ),
          GoRoute(
            path: 'terms',
            builder: (_, _) => const TermsScreen(readOnly: true),
          ),
          GoRoute(
            path: 'how-it-works',
            builder: (context, _) => OnboardingScreen(onDone: context.pop),
          ),
        ],
      ),
      GoRoute(
        path: '/preview',
        redirect: (_, state) => needsExtra(state),
        builder: (_, state) => PreviewScreen(photo: state.extra! as Uint8List),
      ),
      GoRoute(
        path: '/edit-photo',
        redirect: (_, state) => needsExtra(state),
        builder: (_, state) =>
            EditPhotoScreen(photo: state.extra! as Uint8List),
      ),
      GoRoute(
        path: '/analysis',
        redirect: (_, state) => needsExtra(state),
        builder: (_, state) => AnalysisScreen(photo: state.extra! as Uint8List),
      ),
      GoRoute(
        path: '/detection',
        redirect: (_, state) => needsExtra(state),
        builder: (_, state) =>
            DetectionScreen(analysis: state.extra! as LeafAnalysis),
      ),
      GoRoute(
        path: '/result',
        redirect: (_, state) => needsExtra(state),
        builder: (_, state) {
          final args = state.extra! as ResultArgs;
          return ResultScreen(photo: args.photo, decision: args.decision);
        },
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    changed.dispose();
  });
  return router;
});
