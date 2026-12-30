// TID7 (onboarding), TID8 (terms), TID9 (language) and TID3 (guest).
import 'package:agrivision/core/app_state.dart';
import 'package:agrivision/core/router.dart';
import 'package:agrivision/core/config.dart';
import 'package:agrivision/core/theme.dart';
import 'package:agrivision/features/start/onboarding_screen.dart';
import 'package:agrivision/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

void main() {
  testPhone('a new user goes through every step once', (tester, phone) async {
    await phone.open(tester);

    // TID9: choose the language.
    expect(find.text('Choose your language'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // TID7: three pages, and the last one states the limits.
    expect(find.text('Find crop diseases with one photo'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('A clear photo gives a better answer'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not a guaranteed diagnosis'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    // TID8: declining keeps the user on the terms.
    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot use the app'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Accept does nothing until the box is ticked.
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('Terms and privacy'), findsOneWidget);
    // The boxes are below the text, so the terms are scrolled past first.
    await tester.scrollUntilVisible(
      find.textContaining('I accept the terms'),
      200,
    );
    await tester.tap(find.textContaining('I accept the terms'));
    await tester.pump();
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to AgriVision AI'), findsOneWidget);

    final consent = await phone.db.consentFor(AppConfig.termsVersion);
    expect(consent!.sharePhotos, isFalse);
    expect(DateTime.now().difference(consent.acceptedAt).inMinutes, 0);

    // TID3: a guest stays on this phone only.
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Assalam-o-Alaikum!'), findsOneWidget);
    expect(phone.server.requests, everyElement('GET /content/version'));

    // Nothing is asked again after a restart.
    await phone.open(tester);
    expect(find.text('Assalam-o-Alaikum!'), findsOneWidget);
  });

  testPhone('onboarding can be skipped and read again', (tester, phone) async {
    await phone.db.writeSetting('language', 'en');
    await phone.open(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Terms and privacy'), findsOneWidget);

    await phone.skipFirstLaunch(guest: true);
    await phone.open(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How the app works'));
    await tester.pumpAndSettle();
    expect(find.text('Find crop diseases with one photo'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);
  });

  testPhone('with animations the intro plays once and can be skipped', (
    tester,
    phone,
  ) async {
    // Moving pictures never settle, so this test moves the clock itself.
    Future<void> wait(int milliseconds) async {
      for (var i = 0; i < milliseconds; i += 100) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    for (final skip in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(const Locale('en')),
          localizationsDelegates: AppText.localizationsDelegates,
          home: OnboardingScreen(key: ValueKey(skip), onDone: () {}),
        ),
      );
      await wait(500);
      expect(find.text('Wheat. Rice. Cotton.'), findsOneWidget);
      if (skip) {
        await tester.tap(find.text('Skip'));
        await wait(1000);
      } else {
        await wait(5000);
        expect(find.text('One photo of one leaf'), findsOneWidget);
        await wait(6500);
      }
      expect(find.text('Find crop diseases with one photo'), findsOneWidget);
      expect(find.text('Wheat. Rice. Cotton.'), findsNothing);
    }
  });

  testPhone('Urdu is right-to-left, remembered, and can be changed', (
    tester,
    phone,
  ) async {
    TextDirection direction() =>
        Directionality.of(tester.element(find.byType(Text).first));

    await phone.skipFirstLaunch(language: 'ur', guest: true);
    await phone.open(tester);
    expect(find.text('السلام علیکم!'), findsOneWidget);
    expect(direction(), TextDirection.rtl);

    await tester.tap(find.text('سیٹنگز'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);

    await phone.open(tester);
    expect(find.text('Assalam-o-Alaikum!'), findsOneWidget);
    expect(direction(), TextDirection.ltr);
  });

  test('no step can be skipped by opening a later page', () {
    const state = AppState();
    expect(redirectFor(null, '/home'), '/');
    expect(redirectFor(state, '/home'), '/language');
    final language = state.copyWith(language: 'ur');
    expect(redirectFor(language, '/home'), '/onboarding');
    final seen = language.copyWith(onboardingSeen: true);
    expect(redirectFor(seen, '/home'), '/terms');
    final accepted = seen.copyWith(termsAccepted: true);
    expect(redirectFor(accepted, '/home/scan'), '/welcome');
    expect(redirectFor(accepted, '/log-in'), isNull);
    final guest = accepted.copyWith(session: const GuestSession('x'));
    expect(redirectFor(guest, '/home/scan'), isNull);
    expect(redirectFor(guest, '/sign-up'), isNull);
    expect(redirectFor(guest, '/welcome'), '/home');
  });
}
