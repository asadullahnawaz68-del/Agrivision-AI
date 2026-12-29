import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const _size = 224;

/// Value from 0 to 1, then red, green, blue and opacity. No influence is transparent.
const _stops = [
  (0.0, [255, 235, 59, 0]),
  (0.35, [255, 235, 59, 70]),
  (0.65, [255, 152, 0, 140]),
  (1.0, [213, 0, 0, 185]),
];

/// Returns a transparent PNG that covers the whole photo.
///
/// [values] holds the maps row by row, and in each cell one value for every class. Throws
/// when they do not fit together, and then the app asks the server for the heat-map.
Uint8List heatMapPng({
  required List<double> values,
  required int width,
  required int height,
  required int classes,
  required int classIndex,
}) {
  if (width < 1 || height < 1 || values.length != width * height * classes) {
    throw ArgumentError('The maps do not have the expected size');
  }
  RangeError.checkValidIndex(classIndex, values, 'classIndex', classes);
  final cam = [
    for (var cell = 0; cell < width * height; cell++)
      max(values[cell * classes + classIndex], 0.0),
  ];
  final highest = cam.reduce(max);
  final scale = highest > 0 ? 1 / highest : 0.0;

  final picture = img.Image(width: _size, height: _size, numChannels: 4);
  for (final pixel in picture) {
    final value = scale * _between(cam, width, height, pixel.x, pixel.y);
    final [red, green, blue, opacity] = _colour(value);
    pixel.setRgba(red, green, blue, opacity);
  }
  return img.encodePng(picture);
}

/// The value between the four nearest cells (bilinear).
double _between(List<double> cam, int width, int height, int px, int py) {
  final x = ((px + 0.5) * width / _size - 0.5).clamp(0.0, width - 1.0);
  final y = ((py + 0.5) * height / _size - 0.5).clamp(0.0, height - 1.0);
  final (left, top) = (x.floor(), y.floor());
  final (right, bottom) = (min(left + 1, width - 1), min(top + 1, height - 1));
  final (dx, dy) = (x - left, y - top);
  double at(int column, int row) => cam[row * width + column];
  return (at(left, top) * (1 - dx) + at(right, top) * dx) * (1 - dy) +
      (at(left, bottom) * (1 - dx) + at(right, bottom) * dx) * dy;
}

List<int> _colour(double value) {
  for (var i = 1; i < _stops.length; i++) {
    final (end, to) = _stops[i];
    if (value <= end || i == _stops.length - 1) {
      final (start, from) = _stops[i - 1];
      final share = ((value - start) / (end - start)).clamp(0.0, 1.0);
      return [
        for (var c = 0; c < 4; c++)
          (from[c] + (to[c] - from[c]) * share).round(),
      ];
    }
  }
  return _stops.last.$2;
}
