import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:disease_detection/disease_detection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leaf_checks/leaf_checks.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/app_state.dart';
import '../../core/providers.dart';
import '../../data/database.dart';
import 'analysis_controller.dart';
import 'leaf_analysis.dart';

/// Runs the package leaf_checks on the photo. Tests replace it.
final photoCheckerProvider = Provider<PhotoChecker>(
  (ref) =>
      (jpeg) async =>
          checkLeafPhoto(jpeg, await ref.read(leafModelProvider.future)),
);

/// Runs the package disease_detection on the photo. Tests replace it.
final diseaseDetectorProvider = Provider<DiseaseDetector>(
  (ref) => (jpeg, selectedCrop) async {
    final file = await ref.read(detectorFileProvider.future);
    if (file == null) return null;
    return detectDisease(jpeg, file, selectedCrop: selectedCrop);
  },
);

/// The crop chosen before the photo (IC-05). Null means that the app detects it.
class SelectedCrop extends Notifier<String?> {
  @override
  String? build() => null;

  void choose(String? crop) => state = crop;
}

final selectedCropProvider = NotifierProvider<SelectedCrop, String?>(
  SelectedCrop.new,
);

/// The private folder for accepted photos. Other apps cannot read it.
final scanFolderProvider = FutureProvider<Directory>((ref) async {
  final root = await getApplicationDocumentsDirectory();
  return Directory(p.join(root.path, 'scans')).create(recursive: true);
});

/// The owner of the records on this phone.
final scanOwnerProvider = Provider<String>((ref) {
  final session = ref.watch(appStateProvider).value?.session;
  return session is SignedIn ? session.profile.id : 'guest';
});

/// The body of POST /analyses that goes with the photo.
Map<String, dynamic> deviceResult(
  String recordId,
  Prediction prediction, {
  required String modelVersion,
  String? selectedCrop,
}) => {
  'record_id': recordId,
  'class_id': prediction.best.leafClass.id,
  'crop_id': prediction.cropId,
  'disease_id': prediction.best.leafClass.diseaseId,
  'confidence': prediction.best.confidence.clamp(0, 1),
  'model_version': modelVersion,
  'selected_crop': selectedCrop,
  'created_at': DateTime.now().toUtc().toIso8601String(),
};

/// Saves an accepted leaf on this phone. [analysis] is null when the app has no detection
/// model, and then only the photo and the crop are saved.
Future<void> saveScan(
  WidgetRef ref, {
  required String id,
  required Uint8List photo,
  LeafAccepted? leaf,
  LeafAnalysis? analysis,
  String? selectedCrop,
}) async {
  final db = ref.read(databaseProvider);
  final owner = ref.read(scanOwnerProvider);
  final folder = await ref.read(scanFolderProvider.future);
  final file = File(p.join(folder.path, '$id.jpg'));
  await file.writeAsBytes(photo);
  final prediction = analysis?.prediction;
  final server = analysis?.server;
  await db.addScan(
    Scan(
      id: id,
      ownerId: owner,
      photoPath: file.path,
      cropId: prediction?.cropId ?? leaf!.cropId,
      confidence: prediction?.best.confidence ?? leaf!.confidence,
      createdAt: DateTime.now(),
      diseaseId: prediction?.best.leafClass.diseaseId,
      outcome: analysis?.outcome.name,
      topThree: prediction == null
          ? null
          : jsonEncode([
              for (final score in prediction.topThree)
                {
                  'class_id': score.leafClass.id,
                  'confidence': score.confidence,
                },
            ]),
      serverResult: server?.cropId == null
          ? null
          : jsonEncode({
              'crop_id': server!.cropId,
              'disease_id': server.diseaseId,
              'confidence': server.confidence,
            }),
      severityPercent: server?.severityPercent,
      selectedCrop: selectedCrop,
      modelVersion: analysis?.detection.modelVersion,
    ),
  );
}
