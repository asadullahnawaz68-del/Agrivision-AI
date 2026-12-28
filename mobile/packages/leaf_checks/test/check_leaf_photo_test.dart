import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_checks/leaf_checks.dart';

void main() {
  Uint8List photo(String name) =>
      File('test/photos/$name.jpg').readAsBytesSync();

  test('works in the background without a model', () async {
    expect(await checkLeafPhoto(photo('dark'), null), isA<PoorQuality>());
    expect(
      await checkLeafPhoto(photo('wheat_rust'), null),
      isA<LeafModelMissing>(),
    );
  });

  test('a file that is not a photo is an error', () {
    expect(
      checkLeafPhoto(Uint8List.fromList([1, 2, 3]), null),
      throwsException,
    );
  });

  test('the trained model runs, when it is in the assets folder', () async {
    final files = [
      File('assets/leaf_validator.tflite'),
      File('assets/leaf_validator.json'),
    ];
    if (!files.every((f) => f.existsSync())) {
      markTestSkipped('No trained model yet: see ml/README.md');
      return;
    }
    final model = LeafModelFile(
      files[0].readAsBytesSync(),
      LeafModelInfo.fromJson(
        jsonDecode(files[1].readAsStringSync()) as Map<String, dynamic>,
      ),
    );
    final decision = await checkLeafPhoto(photo('wheat_rust'), model);
    expect(decision, isNot(isA<LeafModelMissing>()));
  });
}
