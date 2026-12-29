import 'dart:math';

import 'package:image/image.dart' as img;

import 'area_resize.dart';

enum QualityProblem { blurry, tooDark, tooBright }

class QualityResult {
  const QualityResult({
    required this.sharpness,
    required this.brightness,
    this.problem,
  });

  final double sharpness;
  final double brightness;

  /// Null when the photo is good enough.
  final QualityProblem? problem;

  bool get acceptable => problem == null;
}

/// Rejects blurry, dark and over-exposed photos (IC-03).
///
/// Sharpness is the variance of the Laplacian, divided by the variance of the
/// grey values. Without the division a dark or washed-out photo always looks
/// "blurry", and the farmer would get the wrong advice.
///
/// `ml/input_validation/quality.py` calculates the same numbers. Use it to tune the
/// thresholds, and change both files together.
///
/// The blur threshold comes from 700 dataset photos and copies that were blurred on the
/// computer. 130 refused 55% of the good photos, 20 refuses 3%. Photos from our own phones
/// still have to confirm it (S1-14).
class ImageQualityChecker {
  const ImageQualityChecker({
    this.blurThreshold = 20,
    this.minBrightness = 45,
    this.maxBrightness = 210,
  });

  /// Photos below this sharpness are blurry.
  final double blurThreshold;

  /// Allowed range of the mean grey value (0 is black, 255 is white).
  final double minBrightness;
  final double maxBrightness;

  /// The long side used for the check, so the result does not depend on the camera.
  static const workingSize = 512;

  /// Below this variance the photo is one flat colour and sharpness means nothing.
  static const _flat = 1.0;

  QualityResult check(img.Image photo) {
    final (sharpness, brightness, contrast) = _measure(photo);
    final exposure = brightness < minBrightness
        ? QualityProblem.tooDark
        : brightness > maxBrightness
        ? QualityProblem.tooBright
        : null;

    // Decision table: R1 (blurry) comes before R2 (brightness). The exception is a
    // fully black or white photo, where the exposure is the real problem.
    final blurry = sharpness < blurThreshold;
    final problem = blurry && !(contrast < _flat && exposure != null)
        ? QualityProblem.blurry
        : exposure;
    return QualityResult(
      sharpness: sharpness,
      brightness: brightness,
      problem: problem,
    );
  }

  (double sharpness, double brightness, double contrast) _measure(
    img.Image photo,
  ) {
    final scale = min(1.0, workingSize / max(photo.width, photo.height));
    final width = max(1, (photo.width * scale).round());
    final height = max(1, (photo.height * scale).round());
    final rgb = areaResize(photo, width, height);
    final grey = List<double>.generate(
      width * height,
      (i) =>
          0.299 * rgb[i * 3] + 0.587 * rgb[i * 3 + 1] + 0.114 * rgb[i * 3 + 2],
    );

    final (brightness, contrast) = _meanAndVariance(grey);
    if (contrast < _flat || width < 3 || height < 3) {
      return (0, brightness, contrast);
    }

    final laplacian = <double>[];
    for (var y = 1; y < height - 1; y++) {
      for (var x = 1; x < width - 1; x++) {
        final c = y * width + x;
        laplacian.add(
          grey[c - 1] +
              grey[c + 1] +
              grey[c - width] +
              grey[c + width] -
              4 * grey[c],
        );
      }
    }
    final (_, edges) = _meanAndVariance(laplacian);
    return (1000 * edges / contrast, brightness, contrast);
  }

  (double mean, double variance) _meanAndVariance(List<double> values) {
    var sum = 0.0;
    for (final v in values) {
      sum += v;
    }
    final mean = sum / values.length;
    var squares = 0.0;
    for (final v in values) {
      squares += (v - mean) * (v - mean);
    }
    return (mean, squares / values.length);
  }
}
