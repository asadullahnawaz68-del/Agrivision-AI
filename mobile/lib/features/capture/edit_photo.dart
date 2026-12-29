import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:image/image.dart' as img;

import 'prepare_photo.dart';

/// The smallest part that may be cut out of a photo of [size] pixels, from 0 to 1. A smaller
/// part would not have enough pixels for the checks.
Size smallestCrop(Size size) =>
    Size(min(1, minShortSide / size.width), min(1, minShortSide / size.height));

/// Turns the photo by [turns] quarters to the right, and then cuts out [area], where 0 to 1
/// is the whole turned photo (IC-06). The photo in the gallery is never changed, because the
/// app only works on its own copy.
Future<Uint8List> editPhoto(
  Uint8List jpeg, {
  required int turns,
  required Rect area,
}) => Isolate.run(() {
  var photo = img.decodeJpg(jpeg)!;
  if (turns % 4 != 0) photo = img.copyRotate(photo, angle: 90 * (turns % 4));
  final x = (area.left * photo.width).round();
  final y = (area.top * photo.height).round();
  photo = img.copyCrop(
    photo,
    x: x,
    y: y,
    width: min((area.width * photo.width).round(), photo.width - x),
    height: min((area.height * photo.height).round(), photo.height - y),
  );
  return img.encodeJpg(photo, quality: 92);
});
