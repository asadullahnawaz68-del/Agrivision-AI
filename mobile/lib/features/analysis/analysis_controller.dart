import 'dart:async';

import 'package:disease_detection/disease_detection.dart';
import 'package:flutter/foundation.dart';
import 'package:leaf_checks/leaf_checks.dart';

import '../../data/api_client.dart';
import 'leaf_analysis.dart';

/// IC-07: the steps, in the order in which the farmer sees them.
enum AnalysisStep { checkingPhoto, detectingDisease, estimatingSeverity }

sealed class AnalysisState {
  const AnalysisState();
}

class AnalysisRunning extends AnalysisState {
  const AnalysisRunning(this.step);
  final AnalysisStep step;
}

/// IC-05: the leaf looks like another crop than the selected one.
class CropMismatch extends AnalysisState {
  const CropMismatch({required this.selected, required this.seen});
  final String selected;
  final String seen;
}

class AnalysisTimedOut extends AnalysisState {
  const AnalysisTimedOut({required this.hasPhoneResult});

  /// True when only the server was too slow.
  final bool hasPhoneResult;
}

class AnalysisFailed extends AnalysisState {
  const AnalysisFailed();
}

/// Not a usable leaf photo, or the app has no detection model.
class AnalysisStopped extends AnalysisState {
  const AnalysisStopped(this.decision);
  final LeafPhotoDecision decision;
}

class AnalysisDone extends AnalysisState {
  const AnalysisDone(this.analysis);
  final LeafAnalysis analysis;
}

typedef PhotoChecker = Future<LeafPhotoDecision> Function(Uint8List jpeg);

/// Returns null when the app was built without a detection model.
typedef DiseaseDetector = Future<Detection?> Function(
  Uint8List jpeg,
  String? selectedCrop,
);
typedef OnlineAnalyser = Future<ServerAnalysis> Function(
  Uint8List jpeg,
  Prediction prediction, {
  required String modelVersion,
  String? selectedCrop,
  required Future<void> cancel,
});

/// Runs the steps for one photo and reports the progress (IC-07).
class AnalysisController extends ChangeNotifier {
  AnalysisController({
    required this.photo,
    required this._check,
    required this._detect,
    required this._analyseOnline,
    this._selectedCrop,
    this._phoneTimeout = const Duration(seconds: 20),
  });

  final Uint8List photo;
  final PhotoChecker _check;
  final DiseaseDetector _detect;
  final OnlineAnalyser _analyseOnline;
  final Duration _phoneTimeout;

  String? _selectedCrop;
  LeafAccepted? _leaf;
  Detection? _detection;
  Completer<void> _cancel = Completer();

  /// Changes with every start and cancel, so that late answers of an old run are ignored.
  int _run = 0;

  AnalysisState get state => _state;
  AnalysisState _state = const AnalysisRunning(AnalysisStep.checkingPhoto);

  /// Starts, or tries again. Steps that already worked are not repeated.
  Future<void> start() async {
    final run = ++_run;
    _cancel = Completer();
    void go(AnalysisState next) {
      if (run != _run) return;
      _state = next;
      notifyListeners();
    }

    try {
      if (_leaf == null) {
        go(const AnalysisRunning(AnalysisStep.checkingPhoto));
        final decision = await _check(photo).timeout(_phoneTimeout);
        if (run != _run) return;
        if (decision is! LeafAccepted) return go(AnalysisStopped(decision));
        _leaf = decision;
      }

      if (_detection == null) {
        go(const AnalysisRunning(AnalysisStep.detectingDisease));
        final detection = await _detect(
          photo,
          _selectedCrop,
        ).timeout(_phoneTimeout);
        if (run != _run) return;
        if (detection == null) return go(AnalysisStopped(_leaf!));
        _detection = detection;
        if (detection.prediction.otherCrop case final seen?) {
          return go(CropMismatch(selected: _selectedCrop!, seen: seen));
        }
      }
      await _online(run, _detection!, go);
    } on TimeoutException {
      go(const AnalysisTimedOut(hasPhoneResult: false));
    } on Exception catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
      go(const AnalysisFailed());
    }
  }

  Future<void> _online(
    int run,
    Detection detection,
    void Function(AnalysisState) go,
  ) async {
    final prediction = detection.prediction;
    ServerAnalysis? server;
    if (!prediction.uncertain) {
      go(const AnalysisRunning(AnalysisStep.estimatingSeverity));
      try {
        server = await _analyseOnline(
          photo,
          prediction,
          modelVersion: detection.modelVersion,
          selectedCrop: _selectedCrop,
          cancel: _cancel.future,
        );
      } on Exception catch (e) {
        if (e is ApiFailure && e.code == 'timeout') {
          return go(const AnalysisTimedOut(hasPhoneResult: true));
        }
        // Offline or no answer: the result of the phone counts (R2).
      }
    }
    go(
      AnalysisDone(
        LeafAnalysis(photo: photo, detection: detection, server: server),
      ),
    );
  }

  /// After a mismatch. The crop the farmer chose before may simply be wrong.
  Future<void> useCrop(String crop) {
    if (crop != _selectedCrop) _detection = null;
    _selectedCrop = crop;
    return start();
  }

  /// After the server was too slow.
  void showPhoneResult() {
    cancel();
    _state = AnalysisDone(LeafAnalysis(photo: photo, detection: _detection!));
    notifyListeners();
  }

  /// Closes the request. The work on the phone cannot be stopped, but its answer is ignored.
  void cancel() {
    _run++;
    if (!_cancel.isCompleted) _cancel.complete();
  }

  @override
  void dispose() {
    cancel();
    super.dispose();
  }

  String? get selectedCrop => _selectedCrop;
}
