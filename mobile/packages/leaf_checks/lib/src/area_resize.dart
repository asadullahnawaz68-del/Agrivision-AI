import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Shrinks a photo by averaging the area under each new pixel, like OpenCV's
/// `INTER_AREA`. Returns red, green and blue from 0 to 255, row by row.
///
/// The `average` mode of the image package only averages whole pixels. That adds false
/// edges, which made blurry photos look sharp.
Float32List areaResize(img.Image photo, int width, int height) {
  final columns = _weights(photo.width, width);
  final rows = _weights(photo.height, height);

  // First shrink every row, then add up the rows.
  final narrow = Float64List(width * photo.height * 3);
  final line = Float64List(photo.width * 3);
  for (var y = 0; y < photo.height; y++) {
    var i = 0;
    final pixels = photo.getRange(0, y, photo.width, 1);
    while (pixels.moveNext()) {
      final p = pixels.current;
      line[i++] = p.r.toDouble();
      line[i++] = p.g.toDouble();
      line[i++] = p.b.toDouble();
    }
    for (var x = 0; x < width; x++) {
      final out = (y * width + x) * 3;
      for (final (source, weight) in columns[x]) {
        narrow[out] += weight * line[source * 3];
        narrow[out + 1] += weight * line[source * 3 + 1];
        narrow[out + 2] += weight * line[source * 3 + 2];
      }
    }
  }

  final result = Float32List(width * height * 3);
  final stride = width * 3;
  for (var y = 0; y < height; y++) {
    for (final (source, weight) in rows[y]) {
      for (var i = 0; i < stride; i++) {
        result[y * stride + i] += weight * narrow[source * stride + i];
      }
    }
  }
  return result;
}

/// For each new pixel: the old pixels under it, and how much of it each one covers.
List<List<(int, double)>> _weights(int from, int to) {
  final scale = from / to;
  return List.generate(to, (i) {
    final start = i * scale;
    final end = min(from.toDouble(), (i + 1) * scale);
    return [
      for (var s = start.floor(); s < min(from, end.ceil()); s++)
        (s, (min(end, s + 1.0) - max(start, s.toDouble())) / (end - start)),
    ];
  });
}
