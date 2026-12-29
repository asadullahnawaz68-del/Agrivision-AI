import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

enum PhotoProblem { tooSmall, unsupported }

class PhotoException implements Exception {
  const PhotoException(this.problem);
  final PhotoProblem problem;
}

const minShortSide = 400;
const maxLongSide = 1600;

/// Makes a camera or gallery photo ready for the checks (IC-02 and NFR-05):
/// * only JPEG and PNG, and not smaller than [minShortSide];
/// * turned upright and resized to at most [maxLongSide];
/// * saved as a new JPEG without GPS or any other metadata.
///
/// Runs in the background, because a 12 megapixel photo takes a moment.
Future<Uint8List> preparePhoto(Uint8List original) =>
    Isolate.run(() => preparePhotoSync(original));

Uint8List preparePhotoSync(Uint8List original) {
  final photo = _decode(original);
  if (min(photo.width, photo.height) < minShortSide) {
    throw const PhotoException(PhotoProblem.tooSmall);
  }
  var result = img.bakeOrientation(photo);
  if (max(result.width, result.height) > maxLongSide) {
    result = result.width >= result.height
        ? img.copyResize(
            result,
            width: maxLongSide,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            result,
            height: maxLongSide,
            interpolation: img.Interpolation.average,
          );
  }
  if (result.hasAlpha || result.hasPalette) {
    final page = img.Image(width: result.width, height: result.height)
      ..clear(img.ColorRgb8(255, 255, 255));
    result = img.compositeImage(page, result);
  }
  result
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;
  return img.encodeJpg(result, quality: 92);
}

img.Image _decode(Uint8List bytes) {
  try {
    final decoder = img.findDecoderForData(bytes);
    if (decoder is img.JpegDecoder || decoder is img.PngDecoder) {
      final photo = decoder!.decode(bytes);
      if (photo != null) return photo;
    }
  } on Exception {
    // A damaged file.
  } on RangeError {
    // A file that ends too early.
  }
  throw const PhotoException(PhotoProblem.unsupported);
}
