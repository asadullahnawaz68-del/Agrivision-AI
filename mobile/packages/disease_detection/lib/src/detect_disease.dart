import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'litert_disease_classifier.dart';
import 'prediction.dart';

class Detection {
  const Detection({
    required this.prediction,
    required this.maps,
    required this.bestClass,
    required this.modelVersion,
  });

  final Prediction prediction;

  /// For the heat-map.
  final ClassMaps maps;

  /// The number of the best class in [maps].
  final int bestClass;
  final String modelVersion;
}

/// Runs the detection on a JPEG photo, away from the UI thread (DD-01).
Future<Detection> detectDisease(
  Uint8List jpeg,
  DetectorFile file, {
  String? selectedCrop,
}) => Isolate.run(() {
  final photo = img.decodeJpg(jpeg);
  if (photo == null) throw const FormatException('Not a JPEG photo');
  final classifier = LiteRtDiseaseClassifier(file);
  try {
    final (scores, maps) = classifier.classify(photo);
    final prediction = Prediction.decide(
      scores,
      file.info,
      selectedCrop: selectedCrop,
    );
    return Detection(
      prediction: prediction,
      maps: maps,
      bestClass: file.info.classes.indexOf(prediction.best.leafClass),
      modelVersion: file.info.version,
    );
  } finally {
    classifier.close();
  }
});
