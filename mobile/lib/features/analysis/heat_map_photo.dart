import 'dart:isolate';

import 'package:disease_detection/disease_detection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heat_map/heat_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/api_client.dart';
import '../../data/auth_gateway.dart';
import '../../widgets/common.dart';
import 'leaf_analysis.dart';

/// The photo with a switch for the heat-map (DD-03). It is off at first.
class HeatMapPhoto extends ConsumerStatefulWidget {
  const HeatMapPhoto({super.key, required this.analysis});

  final LeafAnalysis analysis;

  @override
  ConsumerState<HeatMapPhoto> createState() => _HeatMapPhotoState();
}

class _HeatMapPhotoState extends ConsumerState<HeatMapPhoto> {
  Uint8List? _heatMap;
  bool _on = false;
  bool _busy = false;

  Future<void> _switch(bool on) async {
    if (!on || _heatMap != null) return setState(() => _on = on);
    setState(() => _busy = true);
    final heatMap = await _make();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _heatMap = heatMap;
      _on = heatMap != null;
    });
    if (heatMap == null) context.showMessage(context.t.heatMapError);
  }

  /// On the phone when possible, otherwise on the server.
  Future<Uint8List?> _make() async {
    final detection = widget.analysis.detection;
    try {
      return await _onPhone(detection.maps, detection.bestClass);
    } on Error catch (e, stack) {
      // The model has no usable maps.
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
    }
    try {
      return await ref
          .read(apiProvider)
          .heatMap(
            widget.analysis.photo,
            detection.prediction.best.leafClass.id,
          );
    } on ApiFailure {
      return null;
    } on AuthFailure {
      return null;
    }
  }

  static Future<Uint8List> _onPhone(ClassMaps maps, int classIndex) =>
      Isolate.run(
        () => heatMapPng(
          values: maps.values,
          width: maps.width,
          height: maps.height,
          classes: maps.classes,
          classIndex: classIndex,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final heatMap = _heatMap;
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            // Never cropped, so that the heat-map fits the photo exactly.
            child: HeatMapOverlay(
              photo: Image.memory(widget.analysis.photo),
              layers: [if (_on && heatMap != null) heatMap],
              semanticLabel: _on ? t.heatMapText : t.resultTitle,
            ),
          ),
        ),
        SwitchListTile(
          title: Text(t.showHeatMap),
          subtitle: _on ? Text(t.heatMapText) : null,
          value: _on,
          onChanged: _busy ? null : _switch,
        ),
      ],
    );
  }
}
