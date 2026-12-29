import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leaf_checks/leaf_checks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'analysis_controller.dart';
import 'analysis_providers.dart';

/// PID23 (IC-07): shows each step, and can be cancelled. Going back cancels too.
class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key, required this.photo});

  final Uint8List photo;

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  /// The same id on the phone and on the server, so that trying again makes no second record.
  final _id = const Uuid().v4();
  late final AnalysisController _controller;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    final api = ref.read(apiProvider);
    _controller = AnalysisController(
      photo: widget.photo,
      check: ref.read(photoCheckerProvider),
      detect: ref.read(diseaseDetectorProvider),
      selectedCrop: ref.read(selectedCropProvider),
      analyseOnline:
          (
            jpeg,
            prediction, {
            required modelVersion,
            selectedCrop,
            required cancel,
          }) => api.analyse(
            jpeg,
            deviceResult(
              _id,
              prediction,
              modelVersion: modelVersion,
              selectedCrop: selectedCrop,
            ),
            cancel: cancel,
          ),
    )..addListener(_changed);
    unawaited(_controller.start());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed() {
    switch (_controller.state) {
      case AnalysisDone(:final analysis):
        _finish(
          '/detection',
          analysis,
          () => saveScan(
            ref,
            id: _id,
            photo: widget.photo,
            analysis: analysis,
            selectedCrop: _controller.selectedCrop,
          ),
        );
      case AnalysisStopped(:final decision):
        _finish('/result', (photo: widget.photo, decision: decision), () async {
          if (decision is! LeafAccepted) return;
          await saveScan(ref, id: _id, photo: widget.photo, leaf: decision);
        });
      default:
        setState(() {});
    }
  }

  Future<void> _finish(
    String page,
    Object result,
    Future<void> Function() save,
  ) async {
    if (_finished) return;
    _finished = true;
    try {
      await save();
    } on Exception catch (e, stack) {
      // A full phone must not hide the result from the farmer.
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
    }
    if (mounted) context.pushReplacement(page, extra: result);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final state = _controller.state;
    final language = Localizations.localeOf(context).languageCode;
    String crop(String id) =>
        ref.watch(contentProvider).value?.cropName(id, language) ?? id;
    final retake = OutlinedButton(
      onPressed: () => context.go('/home/scan'),
      child: Text(t.retake),
    );
    final retry = FilledButton(
      onPressed: _controller.start,
      child: Text(t.tryAgain),
    );

    return AppPage(
      title: t.analysisTitle,
      buttons: switch (state) {
        CropMismatch(:final selected, :final seen) => [
          FilledButton(
            onPressed: () => _controller.useCrop(seen),
            child: Text(t.useCrop(crop(seen))),
          ),
          OutlinedButton(
            onPressed: () => _controller.useCrop(selected),
            child: Text(t.useCrop(crop(selected))),
          ),
          retake,
        ],
        AnalysisTimedOut(:final hasPhoneResult) => [
          retry,
          if (hasPhoneResult)
            OutlinedButton(
              onPressed: _controller.showPhoneResult,
              child: Text(t.showPhoneResult),
            )
          else
            retake,
        ],
        AnalysisFailed() => [retry, retake],
        _ => [
          OutlinedButton(onPressed: () => context.pop(), child: Text(t.cancel)),
        ],
      },
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.memory(widget.photo, height: 280, fit: BoxFit.cover),
        ),
        const SizedBox(height: 24),
        ...switch (state) {
          AnalysisRunning(:final step) => [
            for (final item in AnalysisStep.values)
              _StepLine(step: item, current: step),
          ],
          CropMismatch(:final selected, :final seen) => _message(
            t.mismatchTitle(crop(selected)),
            t.mismatchText(crop(selected), crop(seen)),
          ),
          AnalysisTimedOut(:final hasPhoneResult) => _message(
            t.timeoutTitle,
            hasPhoneResult ? t.timeoutText : t.timeoutPhoneText,
          ),
          AnalysisFailed() => _message(t.errUnknown, ''),
          AnalysisStopped() || AnalysisDone() => const [],
        },
      ],
    );
  }

  List<Widget> _message(String title, String text) => [
    Semantics(
      liveRegion: true,
      child: Text(title, style: context.text.headlineSmall),
    ),
    const SizedBox(height: 8),
    Text(text),
  ];
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.step, required this.current});

  final AnalysisStep step;
  final AnalysisStep current;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final running = step == current;
    return Semantics(
      liveRegion: running,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          spacing: 14,
          children: [
            SizedBox.square(
              dimension: 26,
              child: running
                  ? const CircularProgressIndicator(strokeWidth: 3)
                  : Icon(
                      step.index < current.index
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: step.index < current.index
                          ? AppColors.green
                          : AppColors.muted,
                    ),
            ),
            Expanded(
              child: Text(switch (step) {
                AnalysisStep.checkingPhoto => t.stepPhoto,
                AnalysisStep.detectingDisease => t.stepDisease,
                AnalysisStep.estimatingSeverity => t.stepSeverity,
              }, style: running ? context.text.titleMedium : null),
            ),
          ],
        ),
      ),
    );
  }
}
