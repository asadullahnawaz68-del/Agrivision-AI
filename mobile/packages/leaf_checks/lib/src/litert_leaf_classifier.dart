import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

import 'area_resize.dart';
import 'input_validator.dart';

/// The model and its label file, as they are stored in the app.
class LeafModelFile {
  const LeafModelFile(this.bytes, this.info);

  /// Returns null when the app was built without a trained model.
  static Future<LeafModelFile?> load([AssetBundle? bundle]) async {
    final assets = bundle ?? rootBundle;
    const folder = 'packages/leaf_checks/assets';
    final manifest = await AssetManifest.loadFromAssetBundle(assets);
    if (!manifest.listAssets().contains('$folder/leaf_validator.tflite')) {
      return null;
    }
    final json = await assets.loadString('$folder/leaf_validator.json');
    final model = await assets.load('$folder/leaf_validator.tflite');
    return LeafModelFile(
      model.buffer.asUint8List(model.offsetInBytes, model.lengthInBytes),
      LeafModelInfo.fromJson(jsonDecode(json) as Map<String, dynamic>),
    );
  }

  final Uint8List bytes;
  final LeafModelInfo info;
}

/// Runs the exported validation model on the phone with LiteRT. Works offline.
class LiteRtLeafClassifier implements LeafClassifier {
  LiteRtLeafClassifier._(this._interpreter, this.info);

  /// Throws when the file is not a model or does not match its labels.
  factory LiteRtLeafClassifier(LeafModelFile file) {
    final info = file.info;
    final interpreter = Interpreter.fromBuffer(file.bytes);
    final outputs = interpreter.getOutputTensor(0).shape.last;
    if (outputs != info.labels.length) {
      interpreter.close();
      throw StateError('The model and its label file do not match');
    }
    return LiteRtLeafClassifier._(interpreter, info);
  }

  final Interpreter _interpreter;

  @override
  final LeafModelInfo info;

  @override
  List<double> classify(img.Image photo) {
    final size = info.inputSize;
    // Red, green and blue from 0 to 255. The scaling is part of the model.
    final input = areaResize(photo, size, size);
    final output = [List<double>.filled(info.labels.length, 0)];
    _interpreter.run(input.buffer.asUint8List(), output);
    return output.first;
  }

  void close() => _interpreter.close();
}
