// TID12 and TID13. The sample photos are the ones from our own Figma screens.
// blurry.jpg is a blurred photo of the Dhan-Shomadhan dataset (CC BY 4.0), see
// ml/data/data_register.csv.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:leaf_checks/leaf_checks.dart';

img.Image photo(String name) =>
    img.decodeJpg(File('test/photos/$name.jpg').readAsBytesSync())!;

img.Image flat(int grey) =>
    img.Image(width: 300, height: 300)..clear(img.ColorRgb8(grey, grey, grey));

void main() {
  const checker = ImageQualityChecker();

  test('sharp, well-lit leaves are accepted', () {
    for (final name in ['wheat_rust', 'rice_healthy', 'cotton_healthy']) {
      expect(checker.check(photo(name)).problem, isNull, reason: name);
    }
  });

  test('TID12: a blurry photo is rejected as blurry', () {
    expect(checker.check(photo('blurry')).problem, QualityProblem.blurry);
    final blurred = img.gaussianBlur(photo('wheat_rust'), radius: 8);
    expect(checker.check(blurred).problem, QualityProblem.blurry);
  });

  test('TID13: a sharp photo in bad light gets the right message', () {
    expect(checker.check(photo('dark')).problem, QualityProblem.tooDark);
    expect(checker.check(photo('bright')).problem, QualityProblem.tooBright);
  });

  test('a covered or fully over-exposed lens is about light, not blur', () {
    expect(checker.check(flat(3)).problem, QualityProblem.tooDark);
    expect(checker.check(flat(255)).problem, QualityProblem.tooBright);
    expect(checker.check(flat(120)).problem, QualityProblem.blurry);
  });

  test('gives the same numbers as the Python tuning script', () {
    final expected =
        jsonDecode(File('test/photos/expected.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final MapEntry(key: name, value: numbers) in expected.entries) {
      final result = checker.check(photo(name));
      final [sharpness as num, brightness as num] = numbers as List<dynamic>;
      expect(result.sharpness, closeTo(sharpness, sharpness * 0.05));
      expect(result.brightness, closeTo(brightness, 1));
    }
  });
}
