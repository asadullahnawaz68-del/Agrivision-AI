import 'dart:typed_data';

import 'detect_disease.dart';
import 'litert_disease_classifier.dart';

/// The numbers for the report (NFR-01, TID36).
class BenchmarkResult {
  const BenchmarkResult({
    required this.modelVersion,
    required this.modelBytes,
    required this.milliseconds,
  });

  /// The limits of NFR-01.
  static const maxModelBytes = 20 * 1000 * 1000;
  static const maxMilliseconds = 1000;

  final String modelVersion;
  final int modelBytes;

  /// One entry for each run, sorted.
  final List<int> milliseconds;

  int get median => milliseconds[milliseconds.length ~/ 2];
  int get slowest => milliseconds.last;
  bool get passed => modelBytes <= maxModelBytes && slowest < maxMilliseconds;

  Map<String, Object> toJson() => {
    'model_version': modelVersion,
    'model_mb': modelBytes / 1e6,
    'runs': milliseconds.length,
    'median_ms': median,
    'slowest_ms': slowest,
    'passed': passed,
  };
}

/// Measures what the farmer waits for: decode the photo, load the model, run it.
///
/// Only a profile or release build on a real phone gives a number for the report. See
/// `mobile/integration_test/detection_benchmark_test.dart`.
Future<BenchmarkResult> benchmark(
  DetectorFile file,
  List<Uint8List> photos, {
  int rounds = 10,
}) async {
  await detectDisease(
    photos.first,
    file,
  ); // the first run also warms up the code
  final times = <int>[];
  for (var round = 0; round < rounds; round++) {
    for (final photo in photos) {
      final watch = Stopwatch()..start();
      await detectDisease(photo, file);
      times.add(watch.elapsedMilliseconds);
    }
  }
  return BenchmarkResult(
    modelVersion: file.info.version,
    modelBytes: file.bytes.length,
    milliseconds: times..sort(),
  );
}
