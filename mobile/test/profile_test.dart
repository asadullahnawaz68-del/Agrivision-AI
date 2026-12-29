// TID20 and TID21, and the update of the database of Sprint 1.
import 'package:agrivision/data/database.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

const _email = 'ali@agrivision.pk';

void main() {
  Future<void> openProfile(WidgetTester tester, TestPhone phone) async {
    phone.server
      ..users[_email] = 'Ali Raza'
      ..extras.addAll({'language': 'en', 'district': 'lahore'});
    phone.auth.signedInAs = _email;
    await phone.skipFirstLaunch();
    await phone.db.writeSetting(
      'profile',
      '{"user_id":"id-$_email","name":"Ali Raza","email":"$_email"}',
    );
    await phone.open(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Raza'));
    await tester.pumpAndSettle();
  }

  testPhone('TID20: the profile is changed on the server', (
    tester,
    phone,
  ) async {
    await openProfile(tester, phone);
    expect(find.text('Lahore'), findsOneWidget);
    await tester.tap(find.text('Lahore'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Multan').hitTestable(),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Multan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wheat'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Profile saved'), findsOneWidget);
    expect(phone.server.extras['district'], 'multan');
    expect(phone.server.extras['main_crops'], ['wheat']);

    // A new language is sent too.
    await phone.changeLanguage(tester, 'ur');
    expect(phone.server.extras['language'], 'ur');
    expect(find.text('ملتان'), findsOneWidget);
  });

  testPhone('TID20: without internet nothing is lost and the message says so', (
    tester,
    phone,
  ) async {
    await openProfile(tester, phone);
    phone.server.offline = true;
    await tester.enterText(find.byType(EditableText).first, 'Ali Khan');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No internet connection'), findsOneWidget);
    expect(find.text('Ali Khan'), findsOneWidget);
  });

  testPhone('TID21: deleting needs a confirmation and clears the phone', (
    tester,
    phone,
  ) async {
    await openProfile(tester, phone);
    for (final owner in ['id-$_email', 'someone-else']) {
      await phone.db.addScan(
        Scan(
          id: owner,
          ownerId: owner,
          photoPath: '${phone.folder.path}/missing.jpg',
          cropId: 'wheat',
          confidence: 1,
          createdAt: DateTime(2026),
        ),
      );
    }
    final button = find.text('Delete account');
    await scrollTo(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep my account'));
    await tester.pumpAndSettle();
    expect(phone.server.users, contains(_email));

    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Delete account'),
    ); // still switched off
    await tester.pumpAndSettle();
    expect(phone.server.users, contains(_email));
    await tester.tap(find.textContaining('I understand'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
    await waitFor(tester, find.text('Welcome to AgriVision AI'));
    await tester.pumpAndSettle();

    expect(phone.server.users, isEmpty);
    expect(phone.auth.signedInAs, isNull);
    final left = await phone.db.select(phone.db.scans).get();
    expect(left.map((s) => s.ownerId), ['someone-else']);
    expect(await phone.db.readSettings(), isNot(contains('profile')));
  });

  test('scans of Sprint 1 are kept after the update of the app', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (old) => old.execute('''
          CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);
          CREATE TABLE consents (terms_version TEXT PRIMARY KEY,
            accepted_at INTEGER NOT NULL, share_photos INTEGER NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0);
          CREATE TABLE scans (id TEXT PRIMARY KEY, owner_id TEXT NOT NULL,
            photo_path TEXT NOT NULL, crop_id TEXT NOT NULL,
            confidence REAL NOT NULL, created_at INTEGER NOT NULL);
          INSERT INTO scans VALUES ('1', 'guest', 'a.jpg', 'wheat', 0.9, 0);
          PRAGMA user_version = 1;
        '''),
      ),
    );
    addTearDown(db.close);
    final scan = await db.select(db.scans).getSingle();
    expect((scan.cropId, scan.outcome), ('wheat', null));
  });
}
