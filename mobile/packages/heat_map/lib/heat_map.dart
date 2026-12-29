/// The heat-map that shows which part of the leaf the model looked at (DD-03, S2-18).
///
/// The model gives one small map for each class. That map is already the weighted sum of
/// Grad-CAM (see `ml/disease_detection/models.py`). What is left is the ReLU, the scale from
/// 0 to 1 and the colours. The server does the same in `backend/app/modules/heatmap/service.py`.
/// Change both together.
library;

export 'src/heat_map_overlay.dart';
export 'src/heat_map_png.dart';
