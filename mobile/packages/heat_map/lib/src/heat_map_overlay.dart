import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Puts transparent pictures, such as the heat-map, exactly over the photo.
class HeatMapOverlay extends StatelessWidget {
  const HeatMapOverlay({
    super.key,
    required this.photo,
    required this.layers,
    required this.semanticLabel,
  });

  /// It decides the size. The layers are stretched to it.
  final Widget photo;
  final List<Uint8List> layers;

  /// Read by a screen reader, because colours alone say nothing to a blind user.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: Stack(
      children: [
        photo,
        for (final layer in layers)
          Positioned.fill(
            child: Image.memory(
              layer,
              fit: BoxFit.fill,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
      ],
    ),
  );
}
