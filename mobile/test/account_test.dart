// TID1 (register), TID2 (log in and out) and TID4 (recovery).
import 'package:agrivision/data/auth_gateway.dart';
import 'package:agrivision/widgets/common.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ButtonStyleButton;

import 'support/fakes.dart';

void main() {
  Future<void> type(WidgetTester tester, String label, String text) =>
      tester.enterText(
        find.ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == 'TextFormField',
          ),
        ),
        text,
      );

  Future<void> tap(WidgetTester tester, String text) async {
    // Some pages have the same words in the title and on the button.
    await tester.tap(
      find.ancestor(
        of: find.text(text),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    // Not pumpAndSettle: the OTP screen counts down for 45 seconds.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testPhone('TID1: register with a phone number, only once', (
    tester,
    phone,
  ) async {
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Sign up');
    await type(tester, 'Full name', 'Ali Raza');
    await type(tester, 'Phone number', '12');
    await tap(tester, 'Send code');
    expect(find.textContaining('Write a mobile number'), findsOneWidget);

    await type(tester, 'Phone number', '0300 0000000');
    await tap(tester, 'Send code');
    expect(find.text('Enter the 6-digit code'), findsOneWidget);
    expect(phone.auth.codesSent, 1);

    await tester.enterText(find.byType(EditableText), '999999');
    await tap(tester, 'Verify');
    expect(find.text('Wrong code, try again'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), '123456');
    await tap(tester, 'Verify');
    expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
    expect(phone.server.users, {'+923000000000': 'Ali Raza'});
    expect(phone.tokens.token, isNotNull);
    // OH-02: the accepted terms reach the server after sign-in.
    expect(phone.server.consents, ['+923000000000']);

    // The same number again: a clear message, and no second SMS.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'Log out');
    await tap(tester, 'Sign up');
    await type(tester, 'Full name', 'Someone');
    await type(tester, 'Phone number', '3000000000');
    await tap(tester, 'Send code');
    expect(find.text('This account exists, please log in'), findsOneWidget);
    expect(phone.auth.codesSent, 1);
  });

  testPhone('registering with an email needs the link', (tester, phone) async {
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Sign up');
    await tap(tester, 'Email');
    await type(tester, 'Full name', 'Ali Raza');
    await type(tester, 'Email', 'ali@agrivision.pk');
    await type(tester, 'Password', 'short');
    await type(tester, 'Confirm password', 'other');
    await tap(tester, 'Create account');
    expect(find.textContaining('at least 8 characters'), findsOneWidget);
    expect(find.text('The passwords are not the same'), findsOneWidget);

    await type(tester, 'Password', 'Agri#2026');
    await type(tester, 'Confirm password', 'Agri#2026');
    await tap(tester, 'Create account');
    expect(find.text('Check your inbox'), findsOneWidget);
    await tap(tester, 'I opened the link');
    expect(find.textContaining('not been opened yet'), findsOneWidget);
    expect(phone.server.users, isEmpty);

    phone.auth.emailVerified = true;
    await tap(tester, 'I opened the link');
    expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
  });

  testPhone('TID2: wrong password, log in, open offline, log out', (
    tester,
    phone,
  ) async {
    phone.auth.passwords['test@agrivision.pk'] = 'Agri#2026';
    phone.server.users['test@agrivision.pk'] = 'Ali Raza';
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Log in');
    await tap(tester, 'Email');
    await type(tester, 'Email', 'test@agrivision.pk');
    await type(tester, 'Password', 'wrong123');
    await tap(tester, 'Log in');
    expect(find.text('Incorrect email or password'), findsOneWidget);

    await type(tester, 'Password', 'Agri#2026');
    await tap(tester, 'Log in');
    expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
    expect(phone.tokens.token, isNotNull);

    phone.server.offline = true;
    await phone.open(tester);
    expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'Log out');
    expect(find.text('Welcome to AgriVision AI'), findsOneWidget);
    expect(phone.tokens.token, isNull);
    expect(phone.auth.signedInAs, isNull);

    await phone.open(tester);
    expect(find.text('Welcome to AgriVision AI'), findsOneWidget);
  });

  testPhone('logging in before the link was opened sends a new link', (
    tester,
    phone,
  ) async {
    phone.auth.passwords['ali@agrivision.pk'] = 'Agri#2026';
    phone.auth.emailVerified = false;
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Log in');
    await tap(tester, 'Email');
    await type(tester, 'Email', 'ali@agrivision.pk');
    await type(tester, 'Password', 'Agri#2026');

    phone.auth.sendError = AuthError.network;
    await tap(tester, 'Log in');
    expect(find.textContaining('No internet connection'), findsOneWidget);
    expect(find.text('Check your inbox'), findsNothing);

    phone.auth.sendError = null;
    await tap(tester, 'Log in');
    expect(find.text('Check your inbox'), findsOneWidget);
    expect(find.textContaining('spam folder'), findsOneWidget);
    expect(phone.auth.linksSent, 1);
  });

  testPhone('when no SMS can be sent, the app says so', (tester, phone) async {
    phone.server.users['+923000000000'] = 'Ali Raza';
    phone.auth.sendError = AuthError.notAvailable;
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Log in');
    await type(tester, 'Phone number', '3000000000');
    await tap(tester, 'Send code');
    expect(find.textContaining('not available right now'), findsOneWidget);
    expect(find.textContaining('Sent to'), findsNothing);

    // No waiting time, because nothing was sent.
    phone.auth.sendError = null;
    await tap(tester, 'Resend code');
    expect(find.textContaining('Sent to'), findsOneWidget);
    expect(find.textContaining('not available right now'), findsNothing);
    expect(phone.auth.codesSent, 1);
  });

  testPhone('an account without a profile can still be finished', (
    tester,
    phone,
  ) async {
    phone.auth.passwords['ali@agrivision.pk'] = 'Agri#2026';
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Log in');
    await tap(tester, 'Email');
    await type(tester, 'Email', 'ali@agrivision.pk');
    await type(tester, 'Password', 'Agri#2026');
    await tap(tester, 'Log in');
    expect(find.text('What is your name?'), findsOneWidget);
    await type(tester, 'Full name', 'Ali Raza');
    await tap(tester, 'Create account');
    expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
  });

  testPhone('a deleted account is logged out at the next start', (
    tester,
    phone,
  ) async {
    phone.auth.signedInAs = 'gone@agrivision.pk';
    await phone.skipFirstLaunch();
    await phone.db.writeSetting(
      'profile',
      '{"user_id":"1","name":"Ali","email":"gone@agrivision.pk"}',
    );
    await phone.open(tester);
    expect(find.text('Welcome to AgriVision AI'), findsOneWidget);
  });

  testPhone('TID4: recovery by email link', (tester, phone) async {
    phone.server.users['test@agrivision.pk'] = 'Ali Raza';
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Log in');
    await tap(tester, 'Forgot password?');
    await type(tester, 'Email', 'unknown@agrivision.pk');
    await tap(tester, 'Send reset link');
    expect(find.text('This email is not registered'), findsOneWidget);
    expect(phone.auth.resetsSent, isEmpty);

    await type(tester, 'Email', 'test@agrivision.pk');
    await tap(tester, 'Send reset link');
    expect(find.text('Reset link sent'), findsOneWidget);
    expect(phone.auth.resetsSent, ['test@agrivision.pk']);
  });

  testPhone('TID4: phone users get in again with a new code', (
    tester,
    phone,
  ) async {
    phone.server.users['+923000000000'] = 'Ali Raza';
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Log in');
    await tap(tester, 'Forgot password?');
    await tap(tester, 'Phone');
    await type(tester, 'Phone number', '3001111111');
    await tap(tester, 'Send code');
    expect(find.text('This phone number is not registered'), findsOneWidget);

    await type(tester, 'Phone number', '3000000000');
    await tap(tester, 'Send code');
    await tester.enterText(find.byType(EditableText), '123456');
    await tap(tester, 'Verify');
    expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
  });

  testPhone('without internet the message says so', (tester, phone) async {
    phone.server.offline = true;
    await phone.skipFirstLaunch();
    await phone.open(tester);
    await tap(tester, 'Log in');
    await type(tester, 'Phone number', '3000000000');
    await tap(tester, 'Send code');
    expect(find.byType(ErrorBanner), findsOneWidget);
    expect(find.textContaining('No internet connection'), findsOneWidget);
  });

  for (final broken in [false, true]) {
    testPhone('a guest who logs in comes to their own home'
        '${broken ? ', also when secure storage fails' : ''}', (
      tester,
      phone,
    ) async {
      phone.tokens.broken = broken;
      phone.auth.passwords['test@agrivision.pk'] = 'Agri#2026';
      phone.server.users['test@agrivision.pk'] = 'Ali Raza';
      await phone.skipFirstLaunch(guest: true);
      await phone.open(tester);
      await tester.tap(find.text('Create a free account to save your history'));
      await tester.pumpAndSettle();
      await tap(tester, 'Already have an account? Log in');
      await tap(tester, 'Email');
      await type(tester, 'Email', 'test@agrivision.pk');
      await type(tester, 'Password', 'Agri#2026');
      await tap(tester, 'Log in');
      expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
      expect(find.text('Password'), findsNothing);
      expect(find.textContaining('Create a free account'), findsNothing);

      await phone.open(tester);
      expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
    });
  }

  testPhone('a guest who registers comes to their own home', (
    tester,
    phone,
  ) async {
    await phone.skipFirstLaunch(guest: true);
    await phone.open(tester);
    await tester.tap(find.text('Create a free account to save your history'));
    await tester.pumpAndSettle();
    await type(tester, 'Full name', 'Ali Raza');
    await type(tester, 'Phone number', '3000000000');
    await tap(tester, 'Send code');
    // The first request arrived, but its answer was lost: the profile is there already.
    phone.server.users['+923000000000'] = 'Ali Raza';
    await tester.enterText(find.byType(EditableText).last, '123456');
    await tap(tester, 'Verify');
    expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
    expect(find.text('Verify'), findsNothing);
    expect(phone.auth.signedInAs, '+923000000000');
  });
}
