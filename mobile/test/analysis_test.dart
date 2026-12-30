// TID23 to TID32 on the screens. The model and the server are fake here. The real model code is
// tested in packages/disease_detection, and the real server code in backend/tests.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:agrivision/data/database.dart';
import 'package:agrivision/features/capture/edit_photo.dart';
import 'package:agrivision/features/capture/photo_guide_screen.dart';
import 'package:disease_detection/disease_detection.dart';
import 'package:flutter/widgets.dart' show Image, ValueKey;
import 'package:material_ui/material_ui.dart' show AppBar;
import 'package:flutter_test/flutter_test.dart';
import 'package:heat_map/heat_map.dart';
import 'package:image/image.dart' as img;
import 'package:leaf_checks/leaf_checks.dart';

import 'support/fakes.dart';

const _classes = [
  DiseaseClass(id: 'rice_blast', cropId: 'rice', diseaseId: 'rice_blast'),
  DiseaseClass(id: 'wheat_healthy', cropId: 'wheat'),
  DiseaseClass(
    id: 'wheat_leaf_rust',
    cropId: 'wheat',
    diseaseId: 'wheat_leaf_rust',
  ),
  DiseaseClass(
    id: 'wheat_stripe_rust',
    cropId: 'wheat',
    diseaseId: 'wheat_stripe_rust',
  ),
];

/// A detector that always sees these scores, with the real rules of the package.
Future<Detection?> Function(Uint8List, String?) sees(List<double> scores) =>
    (_, crop) async {
      final prediction = Prediction.decide(
        scores,
        const DetectorInfo(
          version: '1.0.0',
          classes: _classes,
          inputSize: 224,
          threshold: 0.6,
        ),
        selectedCrop: crop,
      );
      final best = _classes.indexOf(prediction.best.leafClass);
      final values = Float32List(7 * 7 * 4)..[24 * 4 + best] = 3;
      return Detection(
        prediction: prediction,
        maps: ClassMaps(width: 7, height: 7, classes: 4, values: values),
        bestClass: best,
        modelVersion: '1.0.0',
      );
    };

const _rust = [0.02, 0.03, 0.9, 0.05];

Map<String, dynamic> serverSays(String outcome, String disease) => {
  'outcome': outcome,
  'server': {'crop_id': 'wheat', 'disease_id': disease, 'confidence': 0.71},
  'severity': {'percentage': 17.6, 'reason': null, 'overlay_png': null},
};

void main() {
  Future<void> analyse(WidgetTester tester, TestPhone phone) async {
    phone.galleryPhoto = photo(1024, 768);
    phone.decision = const LeafAccepted(cropId: 'wheat', confidence: 0.95);
    await phone.skipFirstLaunch(guest: true);
    await phone.open(tester);
    await tester.tap(find.text('Choose from gallery'));
    await waitFor(tester, find.text('Use photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use photo'));
  }

  Future<Scan> saved(TestPhone phone) =>
      phone.db.select(phone.db.scans).getSingle();

  testPhone('TID27, R2: offline the result of the phone is shown', (
    tester,
    phone,
  ) async {
    phone.detect = sees(_rust);
    phone.server.offline = true;
    await analyse(tester, phone);
    await waitFor(tester, find.text('Result'));
    await tester.pumpAndSettle();
    expect(find.text('Leaf rust'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text('Checked on your phone only'), findsOneWidget);
    expect(find.textContaining('This is measured online'), findsOneWidget);
    final scan = await saved(phone);
    expect((scan.diseaseId, scan.outcome), ('wheat_leaf_rust', 'phoneOnly'));
    expect(scan.severityPercent, isNull);
  });

  testPhone('TID27: a healthy leaf', (tester, phone) async {
    phone.detect = sees([0.01, 0.95, 0.02, 0.02]);
    await analyse(tester, phone);
    await waitFor(tester, find.text('Healthy leaf: Wheat'));
    expect(find.text('About this disease'), findsNothing);
    expect(find.textContaining('of the leaf is affected'), findsNothing);
    expect((await saved(phone)).diseaseId, isNull);
  });

  testPhone('TID28, R1: uncertain with three classes and advice', (
    tester,
    phone,
  ) async {
    phone.detect = sees([0.12, 0.03, 0.48, 0.37]);
    await analyse(tester, phone);
    await waitFor(tester, find.text('We are not sure'));
    await tester.pumpAndSettle();
    for (final text in ['1. Leaf rust', '48%', '37%', '12%']) {
      expect(find.text(text, skipOffstage: false), findsOneWidget);
    }
    expect(find.text('Retake'), findsOneWidget);
    await scrollTo(tester, find.textContaining('ask an agriculture expert'));
    expect(phone.server.requests, isNot(contains('POST /analyses')));
    expect((await saved(phone)).outcome, 'uncertain');
    expect(jsonDecode((await saved(phone)).topThree!), hasLength(3));
  });

  testPhone('TID31, TID33, R4: cross-checked, with the affected part', (
    tester,
    phone,
  ) async {
    phone.detect = sees(_rust);
    phone.server.analysis = serverSays('cross_checked', 'wheat_leaf_rust');
    await analyse(tester, phone);
    await waitFor(tester, find.text('Also confirmed by the online check'));
    expect(find.text('18% of the leaf is affected'), findsOneWidget);
    final scan = await saved(phone);
    expect((scan.outcome, scan.severityPercent), ('crossChecked', 17.6));
  });

  testPhone('TID32, R3: both predictions are shown as uncertain', (
    tester,
    phone,
  ) async {
    phone.detect = sees(_rust);
    phone.server.analysis = serverSays('disagreement', 'wheat_stripe_rust');
    await analyse(tester, phone);
    await waitFor(tester, find.textContaining('Uncertain: The two checks'));
    expect(find.textContaining('Do not spray yet'), findsOneWidget);
    expect(find.text('Leaf rust'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    await scrollTo(tester, find.text('Stripe rust'));
    expect(find.text('71%'), findsOneWidget);
    final scan = await saved(phone);
    expect(scan.outcome, 'disagreement');
    expect(scan.serverResult, contains('wheat_stripe_rust'));
  });

  testPhone(
    'TID24: the selected crop is used, and a mismatch gives a warning',
    (tester, phone) async {
      phone.detect = sees(_rust);
      phone.galleryPhoto = photo(1024, 768);
      phone.decision = const LeafAccepted(cropId: 'wheat', confidence: 0.95);
      await phone.skipFirstLaunch(guest: true);
      await phone.open(tester);
      await tester.tap(find.text('Let the app detect the crop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose from gallery'));
      await waitFor(tester, find.text('Use photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use photo'));
      await waitFor(tester, find.text('This does not look like Rice'));
      expect(find.textContaining('the leaf looks like Wheat'), findsOneWidget);
      expect(await phone.db.select(phone.db.scans).get(), isEmpty);

      await tester.tap(find.text('Check it as Wheat'));
      await waitFor(tester, find.text('Leaf rust'));
      final scan = await saved(phone);
      expect((scan.cropId, scan.selectedCrop), ('wheat', 'wheat'));
    },
  );

  testPhone('TID26: the steps, cancel, timeout and the result of the phone', (
    tester,
    phone,
  ) async {
    final checked = Completer<Detection?>();
    phone.detect = (_, _) => checked.future;
    phone.server.analysisDelay = Completer();
    await analyse(tester, phone);
    await waitFor(tester, find.text('Detecting the disease'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Use photo'), findsOneWidget);
    checked.complete(await sees(_rust)(Uint8List(0), null));
    await tester.pumpAndSettle();
    expect(find.text('Use photo'), findsOneWidget, reason: 'answer ignored');
    expect(await phone.db.select(phone.db.scans).get(), isEmpty);

    await tester.tap(find.text('Use photo'));
    await waitFor(tester, find.text('This is taking too long'));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    await tester.tap(find.text('Show the result of my phone'));
    await waitFor(tester, find.text('Leaf rust'));
    expect((await saved(phone)).outcome, 'phoneOnly');
    phone.server.analysisDelay!.complete();
  });

  testPhone('TID29: the heat-map can be switched on and off', (
    tester,
    phone,
  ) async {
    phone.detect = sees(_rust);
    phone.server.offline = true; // it is built on the phone
    await analyse(tester, phone);
    await waitFor(tester, find.text('Show heat-map'));
    await tester.pumpAndSettle();
    final layers = find.descendant(
      of: find.byType(HeatMapOverlay),
      matching: find.byType(Image),
    );
    expect(layers, findsOneWidget);
    await tester.tap(find.text('Show heat-map'));
    await waitFor(tester, find.textContaining('Red areas'));
    expect(layers, findsNWidgets(2));
    await tester.tap(find.text('Show heat-map'));
    await tester.pumpAndSettle();
    expect(layers, findsOneWidget);
    expect(find.textContaining('Red areas'), findsNothing);
  });

  testPhone('TID30: the description is on the phone, in both languages', (
    tester,
    phone,
  ) async {
    phone.detect = sees(_rust);
    phone.server.offline = true;
    await analyse(tester, phone);
    await waitFor(tester, find.text('About this disease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About this disease'));
    await tester.pumpAndSettle();
    for (final title in ['Symptoms', 'Cause', 'How it spreads']) {
      expect(find.text(title), findsOneWidget);
    }
    await scrollTo(tester, find.textContaining('http'));

    expect(find.textContaining('http'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await phone.changeLanguage(tester, 'ur');
    await tester.tap(find.text('اس بیماری کے بارے میں'));
    await tester.pumpAndSettle();
    expect(find.text('علامات'), findsOneWidget);
    expect(find.textContaining('پتے'), findsWidgets);
  });

  testPhone('TID23: the photo guide has four good and four bad examples', (
    tester,
    phone,
  ) async {
    phone.server.offline = true;
    await phone.skipFirstLaunch(guest: true, language: 'ur');
    await phone.open(tester);
    await tester.tap(find.text('سیٹنگز'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تصویر کی رہنمائی'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(PhotoGuideScreen),
        matching: find.byType(Image, skipOffstage: false),
        skipOffstage: false,
      ),
      findsNWidgets(8),
    );
    await tester.tap(find.text('ٹھیک ہے'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'سیٹنگز'), findsOneWidget);
  });

  group('TID25: crop and rotate', () {
    testPhone('the edited photo is analysed, the original is not changed', (
      tester,
      phone,
    ) async {
      Uint8List? analysed;
      phone.detect = (photo, crop) {
        analysed = photo;
        return sees(_rust)(photo, crop);
      };
      phone.galleryPhoto = photo(1024, 768);
      final original = Uint8List.fromList(phone.galleryPhoto!);
      phone.decision = const LeafAccepted(cropId: 'wheat', confidence: 0.95);
      await phone.skipFirstLaunch(guest: true);
      await phone.open(tester);
      await tester.tap(find.text('Choose from gallery'));
      await waitFor(tester, find.text('Crop and rotate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crop and rotate'));
      await waitFor(
        tester,
        find.byKey(const ValueKey('corner-top-left'), skipOffstage: false),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Rotate right'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('corner-top-left')),
        const Offset(60, 120),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await waitFor(tester, find.text('Use photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use photo'));
      await waitFor(tester, find.text('Result'));

      final edited = img.decodeJpg(analysed!)!;
      expect(edited.width, lessThan(768)); // turned: 768 wide, 1024 high
      expect(edited.height, lessThan(1024));
      expect(edited.height, greaterThan(edited.width));
      expect(phone.galleryPhoto, original);
    });

    test('the right part of the photo is kept', () async {
      // Red on the left, blue on the right.
      final source = img.Image(width: 1000, height: 600);
      for (final pixel in source) {
        pixel.setRgb(pixel.x < 500 ? 200 : 0, 0, pixel.x < 500 ? 0 : 200);
      }
      // A quarter to the right puts the left side at the top.
      final edited = img.decodeJpg(
        await editPhoto(
          img.encodeJpg(source),
          turns: 1,
          area: const Rect.fromLTRB(0, 0, 1, 0.4),
        ),
      )!;
      expect((edited.width, edited.height), (600, 400));
      expect(edited.getPixel(300, 200).r, greaterThan(150));
      expect(smallestCrop(const Size(800, 400)), const Size(0.5, 1));
    });
  });
}
