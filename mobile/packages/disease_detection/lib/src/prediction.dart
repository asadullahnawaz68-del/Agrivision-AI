import 'dart:math';

import 'detector_info.dart';

class ClassScore {
  const ClassScore(this.leafClass, this.confidence);

  final DiseaseClass leafClass;

  /// From 0 to 1. The calibration is part of the model.
  final double confidence;
}

/// What the model says about one leaf.
class Prediction {
  const Prediction({
    required this.topThree,
    required this.uncertain,
    this.otherCrop,
  });

  /// Turns the class scores into an answer.
  ///
  /// * DD-02: below the threshold the answer is "uncertain", with the three best classes.
  /// * IC-05: with a [selectedCrop] only the classes of that crop count. When the model sees
  ///   another crop, [otherCrop] names it, so that the app can warn the farmer.
  factory Prediction.decide(
    List<double> scores,
    DetectorInfo info, {
    String? selectedCrop,
  }) {
    if (scores.length != info.classes.length) {
      throw StateError('The model and its label file do not match');
    }
    final ofCrop = <String, double>{};
    for (final (i, leafClass) in info.classes.indexed) {
      ofCrop.update(
        leafClass.cropId,
        (sum) => sum + scores[i],
        ifAbsent: () => scores[i],
      );
    }
    final selectedShare = selectedCrop == null ? 1.0 : ofCrop[selectedCrop];
    if (selectedShare == null) {
      throw ArgumentError.value(selectedCrop, 'selectedCrop', 'Unknown crop');
    }

    final ranked = [
      for (final (i, leafClass) in info.classes.indexed)
        if (selectedCrop == null || leafClass.cropId == selectedCrop)
          // Divided by the share of the crop, so that the scores add up to 1 again.
          ClassScore(leafClass, scores[i] / max(selectedShare, 1e-9)),
    ]..sort((a, b) => b.confidence.compareTo(a.confidence));

    // More than half of the certainty is on one other crop: a mismatch, not just a doubt.
    String? otherCrop;
    for (final MapEntry(key: crop, value: share) in ofCrop.entries) {
      if (selectedCrop != null && crop != selectedCrop && share > 0.5) {
        otherCrop = crop;
      }
    }
    return Prediction(
      topThree: ranked.take(3).toList(),
      uncertain: ranked.first.confidence < info.threshold,
      otherCrop: otherCrop,
    );
  }

  /// Best first.
  final List<ClassScore> topThree;
  final bool uncertain;

  /// The crop the model sees, when it is not the crop that the farmer selected.
  final String? otherCrop;

  ClassScore get best => topThree.first;
  String get cropId => best.leafClass.cropId;
  bool get healthy => best.leafClass.healthy;
}
