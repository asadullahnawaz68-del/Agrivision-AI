// NFR-01 (S2-13): the detection time on a real phone. Connect the phone and run:
//
//   flutter drive --profile --driver=test_driver/integration_test.dart \
//     --target=integration_test/detection_benchmark_test.dart
//
// Write the printed line in the report, with the name of the phone and its memory. Do it on at
// least two phones. An emulator or a debug build gives numbers that mean nothing.
import 'dart:convert';

import 'package:disease_detection/disease_detection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('detection takes less than 1 second', (tester) async {
    final file = await DetectorFile.load();
    if (file == null) {
      fail('Train and export the detection model first: ml/README.md');
    }
    final photos = [
      for (final name in ['good_1', 'good_2', 'good_3', 'good_4'])
        (await rootBundle.load('assets/guide/$name.jpg')).buffer.asUint8List(),
    ];
    final result = await benchmark(file, photos);
    binding.reportData = result.toJson();
    // ignore: avoid_print
    print('NFR-01: ${jsonEncode(result.toJson())}');
    expect(result.passed, isTrue);
  });
}
