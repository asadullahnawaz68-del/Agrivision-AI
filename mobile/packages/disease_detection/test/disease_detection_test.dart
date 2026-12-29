// TID24 (the rule), TID27 and TID28 (the rule), TID36 (the calculation).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:disease_detection/disease_detection.dart';
import 'package:flutter_test/flutter_test.dart';

/// A small model with random weights, made by ml/tests/make_fixture.py.
DetectorFile fixture([String folder = 'test/fixture']) => DetectorFile(
  File('$folder/disease_detector.tflite').readAsBytesSync(),
  DetectorInfo.fromJson(
    jsonDecode(File('$folder/disease_detector.json').readAsStringSync())
        as Map<String, dynamic>,
  ),
);

Uint8List photo(String name) =>
    File('../leaf_checks/test/photos/$name.jpg').readAsBytesSync();

void main() {
  final info = fixture().info;

  /// Scores with these values, and zero for the other classes.
  List<double> scores(Map<String, double> values) => [
    for (final c in info.classes) values[c.id] ?? 0,
  ];

  group('Prediction.decide', () {
    test('R2: a sure answer has a crop, a disease and a confidence', () {
      final p = Prediction.decide(
        scores({'wheat_leaf_rust': 0.9, 'wheat_healthy': 0.1}),
        info,
      );
      expect(p.uncertain, isFalse);
      expect(
        (p.cropId, p.best.leafClass.diseaseId),
        ('wheat', 'wheat_leaf_rust'),
      );
      expect(p.best.confidence, 0.9);
      expect(p.healthy, isFalse);
    });

    test('a healthy leaf has no disease', () {
      final p = Prediction.decide(scores({'rice_healthy': 0.97}), info);
      expect((p.healthy, p.cropId), (true, 'rice'));
    });

    test('R1: below the threshold it is uncertain, with the best three', () {
      final p = Prediction.decide(
        scores({
          'wheat_leaf_rust': 0.3,
          'wheat_stripe_rust': 0.4,
          'rice_blast': 0.2,
          'rice_healthy': 0.1,
        }),
        info,
      );
      expect(p.uncertain, isTrue);
      expect(
        [for (final s in p.topThree) s.leafClass.id],
        ['wheat_stripe_rust', 'wheat_leaf_rust', 'rice_blast'],
      );
    });

    test('exactly at the threshold it is certain', () {
      final p = Prediction.decide(
        scores({'rice_blast': info.threshold, 'rice_healthy': 0.4}),
        info,
      );
      expect(p.uncertain, isFalse);
    });

    test('IC-05: only the classes of the selected crop count', () {
      final p = Prediction.decide(
        scores({
          'wheat_leaf_rust': 0.4,
          'wheat_healthy': 0.1,
          'rice_blast': 0.45,
        }),
        info,
        selectedCrop: 'wheat',
      );
      expect(p.best.leafClass.id, 'wheat_leaf_rust');
      expect(p.best.confidence, closeTo(0.8, 1e-9));
      expect({for (final s in p.topThree) s.leafClass.cropId}, {'wheat'});
      expect(p.otherCrop, isNull);
    });

    test('IC-05: another crop in the photo gives a warning', () {
      final p = Prediction.decide(
        scores({'wheat_leaf_rust': 0.9, 'rice_blast': 0.1}),
        info,
        selectedCrop: 'rice',
      );
      expect(p.otherCrop, 'wheat');
      expect(p.cropId, 'rice');
    });

    test('wrong input is an error, not a guess', () {
      expect(() => Prediction.decide([0.5, 0.5], info), throwsStateError);
      expect(
        () => Prediction.decide(scores({}), info, selectedCrop: 'banana'),
        throwsArgumentError,
      );
    });
  });

  group('LiteRT', () {
    test('gives the same numbers as the Python script', () async {
      final expected =
          jsonDecode(File('test/fixture/expected.json').readAsStringSync())
              as Map<String, dynamic>;
      for (final MapEntry(key: name, value: values) in expected.entries) {
        final detection = await detectDisease(photo(name), fixture());
        final numbers = (values as Map<String, dynamic>)['scores'] as List;
        for (final score in detection.prediction.topThree) {
          final i = info.classes.indexWhere((c) => c.id == score.leafClass.id);
          expect(score.confidence, closeTo(numbers[i] as num, 0.02));
        }
        final maps = detection.maps;
        expect((maps.width, maps.height, maps.classes), (8, 8, 11));
        final row = values['first_map_row'] as List;
        for (var x = 0; x < maps.width; x++) {
          expect(maps.values[x * maps.classes], closeTo(row[x] as num, 0.1));
        }
        expect(
          info.classes[detection.bestClass].id,
          detection.prediction.best.leafClass.id,
        );
      }
    });

    test('a file that does not match its labels is refused', () {
      final file = fixture();
      final wrong = DetectorFile(
        file.bytes,
        DetectorInfo(
          version: '1',
          classes: info.classes.sublist(1),
          inputSize: 32,
          threshold: 0.5,
        ),
      );
      expect(() => LiteRtDiseaseClassifier(wrong), throwsStateError);
      expect(detectDisease(Uint8List.fromList([1, 2]), file), throwsException);
    });

    test('the trained model fits the limits, when it is there', () async {
      if (!File('assets/disease_detector.tflite').existsSync()) {
        markTestSkipped('No trained model yet: see ml/README.md');
        return;
      }
      final file = fixture('assets');
      expect(file.bytes.length, lessThan(BenchmarkResult.maxModelBytes));
      final detection = await detectDisease(photo('wheat_rust'), file);
      expect(detection.prediction.topThree, hasLength(3));
    });
  });

  test(
    'NFR-01: the benchmark reports the median and the slowest run',
    () async {
      final result = await benchmark(fixture(), [
        photo('wheat_rust'),
      ], rounds: 3);
      expect(result.milliseconds, hasLength(3));
      expect(result.median, lessThanOrEqualTo(result.slowest));
      const slow = BenchmarkResult(
        modelVersion: '1',
        modelBytes: 5000000,
        milliseconds: [300, 400, 1200],
      );
      expect((slow.median, slow.slowest, slow.passed), (400, 1200, false));
    },
  );
}
