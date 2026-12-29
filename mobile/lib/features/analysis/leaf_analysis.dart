import 'dart:typed_data';

import 'package:disease_detection/disease_detection.dart';

import '../../data/api_client.dart';

/// The rules of the decision table "Final Result of a Detection" (DD-01, DD-02, DD-05).
enum ResultOutcome {
  /// R1: the phone is not sure. The three best classes are shown.
  uncertain,

  /// R2: offline, or the server had no answer. The result of the phone counts.
  phoneOnly,

  /// R3: the server sees something else. Both predictions are shown as uncertain.
  disagreement,

  /// R4: both agree.
  crossChecked,
}

/// Everything about one finished analysis.
class LeafAnalysis {
  const LeafAnalysis({
    required this.photo,
    required this.detection,
    this.server,
  });

  final Uint8List photo;
  final Detection detection;

  /// Null when the phone was offline or not sure.
  final ServerAnalysis? server;

  Prediction get prediction => detection.prediction;

  ResultOutcome get outcome {
    if (prediction.uncertain) return ResultOutcome.uncertain;
    return switch (server?.outcome) {
      'cross_checked' => ResultOutcome.crossChecked,
      'disagreement' => ResultOutcome.disagreement,
      _ => ResultOutcome.phoneOnly,
    };
  }
}
