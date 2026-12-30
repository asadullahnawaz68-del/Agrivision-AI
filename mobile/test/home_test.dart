// PID14 and PID15: the home screen shows only what the profile and this phone really have.
import 'package:agrivision/data/database.dart';
import 'package:agrivision/widgets/app_tabs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

const _email = 'test@agrivision.pk';

void main() {
  Future<void> openHome(
    WidgetTester tester,
    TestPhone phone, {
    String language = 'en',
    Map<String, dynamic> profile = const {},
  }) async {
    phone.auth.signedInAs = _email;
    phone.server
      ..users[_email] = 'Ali Raza'
      ..extras.addAll({'language': language, ...profile});
    await phone.skipFirstLaunch(language: language);
    await phone.db.writeSetting(
      'profile',
      '{"user_id":"id-$_email","name":"Ali Raza","email":"$_email"}',
    );
    await phone.open(tester);
  }

  Future<void> addScan(TestPhone phone, String id, String crop, DateTime at) =>
      phone.db.addScan(
        Scan(
          id: id,
          ownerId: 'id-$_email',
          photoPath: '/none/$id.jpg',
          cropId: crop,
          confidence: 0.9,
          createdAt: at,
        ),
      );

  Future<void> see(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testPhone('a new account sees what to do first, and no figures', (
    tester,
    phone,
  ) async {
    await openHome(tester, phone);
    expect(find.text('Assalam-o-Alaikum, Ali Raza!'), findsOneWidget);
    expect(find.textContaining('Create a free account'), findsNothing);
    expect(find.text('Your first scan'), findsOneWidget);
    expect(find.text('This month'), findsNothing);

    await tester.tap(find.text('Complete your profile'));
    await tester.pumpAndSettle();
    expect(find.text('Crops you grow'), findsOneWidget);
  });

  testPhone('the figures are counted from the scans on this phone', (
    tester,
    phone,
  ) async {
    final now = DateTime.now();
    await addScan(phone, 'a', 'rice', now);
    await addScan(phone, 'b', 'cotton', now);
    await addScan(phone, 'c', 'rice', DateTime(now.year - 1, 3, 5));
    await openHome(
      tester,
      phone,
      profile: {
        'district': 'multan',
        'main_crops': ['rice'],
      },
    );
    expect(find.textContaining('Multan'), findsOneWidget);
    expect(find.text('Complete your profile'), findsNothing);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2)); // this month, and crops
    await see(tester, find.text('3 diseases  •  You grow this'));
  });

  testPhone('the disease guide filters by crop and opens a disease', (
    tester,
    phone,
  ) async {
    await openHome(tester, phone);
    await tester.tap(find.text('Diseases'));
    await tester.pumpAndSettle();
    expect(find.text('Leaf curl'), findsOneWidget);
    await tester.tap(find.text('Rice').first);
    await tester.pumpAndSettle();
    expect(find.text('Leaf curl'), findsNothing);
    await tester.tap(find.text('Blast'));
    await tester.pumpAndSettle();
    expect(find.text('Symptoms'), findsOneWidget);
    expect(find.text('Example picture'), findsOneWidget);
  });

  for (final language in ['en', 'ur']) {
    testPhone(
      'the main pages fit a small phone with large letters: $language',
      (tester, phone) async {
        tester.view
          ..physicalSize = const Size(640, 1136)
          ..devicePixelRatio = 2;
        tester.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await addScan(phone, 'a', 'rice', DateTime.now());
        await openHome(tester, phone, language: language);
        // An overflow is an exception, and that fails the test.
        for (var i = 0; i < 10; i++) {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -350),
          );
          await tester.pumpAndSettle();
        }
        for (var tab = 1; tab < 4; tab++) {
          final labels = find.descendant(
            of: find.byType(AppTabs),
            matching: find.byType(Text),
          );
          await tester.tap(labels.at(tab));
          await tester.pumpAndSettle();
        }
        expect(find.text('Ali Raza'), findsOneWidget);
      },
    );
  }
}
