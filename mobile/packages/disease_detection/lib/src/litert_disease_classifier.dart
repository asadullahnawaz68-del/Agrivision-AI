import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;
import 'package:leaf_checks/leaf_checks.dart' show areaResize;

import 'detector_info.dart';

/// The model and its label file, as they are stored in the app.
class DetectorFile {
  const DetectorFile(this.bytes, this.info);

  /// Returns null when the app was built without a trained model.
  static Future<DetectorFile?> load([AssetBundle? bundle]) async {
    final assets = bundle ?? rootBundle;
    const folder = 'packages/disease_detection/assets';
    final manifest = await AssetManifest.loadFromAssetBundle(assets);
    if (!manifest.listAssets().contains('$folder/disease_detector.tflite')) {
      return null;
    }
    final json = await assets.loadString('$folder/disease_detector.json');
    final model = await assets.load('$folder/disease_detector.tflite');
    return DetectorFile(
      model.buffer.asUint8List(model.offsetInBytes, model.lengthInBytes),
      DetectorInfo.fromJson(jsonDecode(json) as Map<String, dynamic>),
    );
  }

  final Uint8List bytes;
  final DetectorInfo info;
}

/// The second output of the model: one small map for each class, for the heat-map (DD-03).
class ClassMaps {
  const ClassMaps({
    required this.width,
    required this.height,
    required this.classes,
    required this.values,
  });

  final int width;
  final int height;
  final int classes;

  /// Row by row, and in each cell one value for every class.
  final Float32List values;
}

/// Runs the exported detection model on the phone with LiteRT. Works offline.
class LiteRtDiseaseClassifier {
  LiteRtDiseaseClassifier._(
    this._interpreter,
    this.info,
    this._scores,
    this._maps,
    this._mapShape,
  );

  /// Throws when the file is not a model or does not match its labels.
  factory LiteRtDiseaseClassifier(DetectorFile file) {
    final interpreter = Interpreter.fromBuffer(file.bytes);
    final shapes = [
      for (final tensor in interpreter.getOutputTensors()) tensor.shape,
    ];
    // The converter may swap the two outputs, so they are found by their shape.
    final scores = shapes.indexWhere((shape) => shape.length == 2);
    final maps = shapes.indexWhere((shape) => shape.length == 4);
    final classes = file.info.classes.length;
    if (scores < 0 ||
        maps < 0 ||
        shapes[scores].last != classes ||
        shapes[maps].last != classes) {
      interpreter.close();
      throw StateError('The model and its label file do not match');
    }
    return LiteRtDiseaseClassifier._(
      interpreter,
      file.info,
      scores,
      maps,
      shapes[maps],
    );
  }

  final Interpreter _interpreter;
  final DetectorInfo info;
  final int _scores;
  final int _maps;
  final List<int> _mapShape;

  (List<double> scores, ClassMaps maps) classify(img.Image photo) {
    final size = info.inputSize;
    // Red, green and blue from 0 to 255. The scaling is part of the model.
    final input = areaResize(photo, size, size);
    final scores = [List<double>.filled(info.classes.length, 0)];
    final [_, height, width, classes] = _mapShape;
    final maps = Uint8List(height * width * classes * 4);
    _interpreter.runForMultipleInputs(
      [input.buffer.asUint8List()],
      {_scores: scores, _maps: maps.buffer},
    );
    return (
      scores.first,
      ClassMaps(
        width: width,
        height: height,
        classes: classes,
        values: maps.buffer.asFloat32List(),
      ),
    );
  }

  void close() => _interpreter.close();
}
