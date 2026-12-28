import 'package:image/image.dart' as img;

/// The label the model uses for everything that is not a supported leaf.
const otherLabel = 'other';

/// Written next to the model file when it is exported.
class LeafModelInfo {
  const LeafModelInfo({
    required this.version,
    required this.labels,
    required this.inputSize,
    required this.threshold,
  });

  factory LeafModelInfo.fromJson(Map<String, dynamic> json) {
    final info = LeafModelInfo(
      version: json['version'] as String,
      labels: (json['labels'] as List<dynamic>).cast<String>(),
      inputSize: json['input_size'] as int,
      threshold: (json['threshold'] as num).toDouble(),
    );
    if (!info.labels.contains(otherLabel)) {
      throw const FormatException('The model needs an "other" label');
    }
    return info;
  }

  final String version;

  /// Crop ids (`wheat`, `rice`, `cotton`) and [otherLabel], in model output order.
  final List<String> labels;
  final int inputSize;

  /// Chosen on the validation set so that at least 90% of other images are rejected.
  final double threshold;
}

/// Runs the model. Tests use a fake one.
abstract interface class LeafClassifier {
  LeafModelInfo get info;

  /// One probability for each label.
  List<double> classify(img.Image photo);
}

class ValidationResult {
  const ValidationResult({
    required this.supportedLeaf,
    required this.confidence,
    this.cropId,
  });

  final bool supportedLeaf;

  /// The most likely crop. Null when the photo is not a supported leaf.
  final String? cropId;
  final double confidence;
}

/// Decides whether the photo is a leaf of a supported crop (IC-04).
class InputValidator {
  const InputValidator(this._classifier);

  final LeafClassifier _classifier;

  ValidationResult validate(img.Image photo) {
    final info = _classifier.info;
    final scores = _classifier.classify(photo);
    if (scores.length != info.labels.length) {
      throw StateError('The model and its label file do not match');
    }
    var best = 0;
    for (var i = 1; i < scores.length; i++) {
      if (scores[i] > scores[best]) best = i;
    }
    final label = info.labels[best];
    final supported = label != otherLabel && scores[best] >= info.threshold;
    return ValidationResult(
      supportedLeaf: supported,
      confidence: scores[best],
      cropId: supported ? label : null,
    );
  }
}
