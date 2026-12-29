/// One output of the model: a disease of a crop, or the healthy leaf of a crop.
class DiseaseClass {
  const DiseaseClass({required this.id, required this.cropId, this.diseaseId});

  factory DiseaseClass.fromJson(Map<String, dynamic> json) => DiseaseClass(
    id: json['id'] as String,
    cropId: json['crop_id'] as String,
    diseaseId: json['disease_id'] as String?,
  );

  final String id;
  final String cropId;

  /// The id in the knowledge base. Null means healthy.
  final String? diseaseId;

  bool get healthy => diseaseId == null;
}

/// Written next to the model file when it is exported.
class DetectorInfo {
  const DetectorInfo({
    required this.version,
    required this.classes,
    required this.inputSize,
    required this.threshold,
  });

  factory DetectorInfo.fromJson(Map<String, dynamic> json) => DetectorInfo(
    version: json['version'] as String,
    classes: [
      for (final item in json['classes'] as List<dynamic>)
        DiseaseClass.fromJson(item as Map<String, dynamic>),
    ],
    inputSize: json['input_size'] as int,
    threshold: (json['threshold'] as num).toDouble(),
  );

  final String version;

  /// In the order of the model outputs.
  final List<DiseaseClass> classes;
  final int inputSize;

  /// Below this confidence a result is "uncertain". It was chosen on the validation photos so
  /// that 95% of the certain answers are right (S2-11).
  final double threshold;
}
