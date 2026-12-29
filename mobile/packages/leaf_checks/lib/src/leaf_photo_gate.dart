import 'package:image/image.dart' as img;

import 'image_quality_checker.dart';
import 'input_validator.dart';

/// The answer for one photo. The app shows one screen for each case.
sealed class LeafPhotoDecision {
  const LeafPhotoDecision();
}

/// Rules R1 and R2: ask for a better photo.
class PoorQuality extends LeafPhotoDecision {
  const PoorQuality(this.problem);
  final QualityProblem problem;
}

/// Rules R3 and R4: not a leaf, another crop, or not sure enough.
class NotSupportedLeaf extends LeafPhotoDecision {
  const NotSupportedLeaf();
}

/// Rule R5: continue to disease detection.
class LeafAccepted extends LeafPhotoDecision {
  const LeafAccepted({required this.cropId, required this.confidence});
  final String cropId;
  final double confidence;
}

/// The quality is fine, but the model file is not in the app yet.
///
/// This is never treated as accepted: without the model we would guess.
class LeafModelMissing extends LeafPhotoDecision {
  const LeafModelMissing();
}

/// The Sprint 1 decision table "Accepting a Leaf Photo for Analysis".
class LeafPhotoGate {
  const LeafPhotoGate({
    this.quality = const ImageQualityChecker(),
    required this.classifier,
  });

  final ImageQualityChecker quality;

  /// Null while there is no trained model.
  final LeafClassifier? classifier;

  LeafPhotoDecision decide(img.Image photo) {
    final problem = quality.check(photo).problem;
    if (problem != null) return PoorQuality(problem);

    final classifier = this.classifier;
    if (classifier == null) return const LeafModelMissing();

    final result = InputValidator(classifier).validate(photo);
    if (!result.supportedLeaf) return const NotSupportedLeaf();
    return LeafAccepted(cropId: result.cropId!, confidence: result.confidence);
  }
}
