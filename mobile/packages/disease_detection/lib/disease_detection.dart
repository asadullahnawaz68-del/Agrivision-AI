/// Finds the crop and the disease on the phone, without internet.
///
/// The app calls [detectDisease] after `checkLeafPhoto` accepted the photo. The rules for
/// "uncertain" and for the selected crop are in [Prediction.decide].
library;

export 'src/benchmark.dart';
export 'src/detect_disease.dart';
export 'src/detector_info.dart';
export 'src/litert_disease_classifier.dart';
export 'src/prediction.dart';
