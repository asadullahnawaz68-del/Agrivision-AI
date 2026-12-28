import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'leaf_photo_gate.dart';
import 'litert_leaf_classifier.dart';

/// Applies all the rules to a JPEG photo, away from the UI thread so that the app does
/// not freeze on a slow phone. Pass a null [model] when the app has no trained model yet.
Future<LeafPhotoDecision> checkLeafPhoto(Uint8List jpeg, LeafModelFile? model) {
  return Isolate.run(() {
    final photo = img.decodeJpg(jpeg);
    if (photo == null) throw const FormatException('Not a JPEG photo');
    final classifier = model == null ? null : LiteRtLeafClassifier(model);
    try {
      return LeafPhotoGate(classifier: classifier).decide(photo);
    } finally {
      classifier?.close();
    }
  });
}
