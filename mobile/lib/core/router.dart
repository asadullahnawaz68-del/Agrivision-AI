import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leaf_checks/leaf_checks.dart';

import '../features/account/finish_screen.dart';
import '../features/account/log_in_screen.dart';
import '../features/account/otp_screen.dart';
import '../features/account/recover_screen.dart';
import '../features/account/sign_up_screen.dart';
import '../features/account/verify_email_screen.dart';
import '../features/capture/preview_screen.dart';
import '../features/capture/result_screen.dart';
import '../features/capture/scan_screen.dart';
import '../features/home/home_screen.dart';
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

bool _isAppPage(String location) =>
    location.startsWith('/home') ||
    location == '/preview' ||
    location == '/result';

final routerProvider = Provider<GoRouter>((ref) {
  final changed = ValueNotifier(0);
  ref.listen(appStateProvider, (_, _) => changed.value++);
  // Photos and phone numbers are passed in memory. They are gone when Android closed the
  // app in the background, and then the user starts again from the home screen.
  String? needsExtra(GoRouterState state) =>
      state.extra == null ? '/home' : null;

  final router = GoRouter(
    refreshListenable: changed,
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
          GoRoute(path: 'scans', builder: (_, _) => const ScansScreen()),
          GoRoute(path: 'settings', builder: (_, _) => const SettingsScreen()),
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
