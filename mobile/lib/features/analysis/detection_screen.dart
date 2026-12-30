import 'package:disease_detection/disease_detection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/api_client.dart';
import '../../widgets/common.dart';
import '../capture/photo_actions.dart';
import '../home/guest_banner.dart';
import 'heat_map_photo.dart';
import 'leaf_analysis.dart';

/// PID26 to PID29: the result for each rule of the decision table.
class DetectionScreen extends ConsumerWidget {
  const DetectionScreen({super.key, required this.analysis});

  final LeafAnalysis analysis;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final prediction = analysis.prediction;
    final diseaseId = prediction.best.leafClass.diseaseId;
    final unsure =
        analysis.outcome == ResultOutcome.uncertain ||
        analysis.outcome == ResultOutcome.disagreement;
    return AppPage(
      title: t.resultTitle,
      buttons: [
        if (!unsure && diseaseId != null)
          FilledButton(
            onPressed: () => context.push('/home/disease/$diseaseId'),
            child: Text(t.aboutDisease),
          ),
        if (unsure) ...[
          FilledButton(
            onPressed: () => context.go('/home/scan'),
            child: Text(t.retake),
          ),
          BusyButton(
            label: t.chooseAnother,
            outlined: true,
            onPressed: () => pickFromGallery(context, ref),
          ),
        ] else
          OutlinedButton(
            onPressed: () => context.go('/home'),
            child: Text(t.scanAnother),
          ),
      ],
      children: [
        HeatMapPhoto(analysis: analysis),
        const SizedBox(height: 8),
        ...switch (analysis.outcome) {
          ResultOutcome.uncertain => _uncertain(context, ref),
          ResultOutcome.disagreement => _disagreement(context, ref),
          _ when prediction.healthy => _healthy(context, ref),
          _ => _disease(context, ref),
        },
        const SizedBox(height: 16),
        Text(
          t.decisionSupport,
          style: context.text.bodySmall,
          textAlign: TextAlign.center,
        ),
        if (ref.watch(appStateProvider).value?.session is GuestSession)
          const GuestBanner(),
      ],
    );
  }

  List<Widget> _uncertain(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return [
      Text(t.uncertainTitle, style: context.text.headlineSmall),
      Text(t.uncertainText),
      const SizedBox(height: 12),
      for (final (i, score) in analysis.prediction.topThree.indexed)
        _ScoreCard(
          title: '${i + 1}. ${_className(context, ref, score.leafClass)}',
          confidence: score.confidence,
          // The description helps to compare the three with the leaf.
          diseaseId: score.leafClass.diseaseId,
        ),
      const SizedBox(height: 8),
      IconLine(Icons.support_agent, t.uncertainAdvice),
    ];
  }

  List<Widget> _disagreement(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final best = analysis.prediction.best;
    final server = analysis.server!;
    return [
      Card(
        color: const Color(0xFFFFF3D3),
        child: ListTile(
          leading: const Icon(Icons.warning),
          title: Text(
            '${t.uncertain}: ${t.disagreementTitle}',
            style: context.text.titleMedium,
          ),
          subtitle: Text(t.disagreementText),
        ),
      ),
      const SizedBox(height: 12),
      Text(t.checkPhone, style: context.text.titleMedium),
      _ScoreCard(
        title: _className(context, ref, best.leafClass),
        confidence: best.confidence,
        diseaseId: best.leafClass.diseaseId,
      ),
      Text(t.checkOnline, style: context.text.titleMedium),
      _ScoreCard(
        title: _name(context, ref, server.cropId!, server.diseaseId),
        confidence: server.confidence!,
        diseaseId: server.diseaseId,
      ),
    ];
  }

  List<Widget> _healthy(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final best = analysis.prediction.best;
    return [
      const Icon(Icons.check_circle, size: 56, color: AppColors.green),
      Text(
        _className(context, ref, best.leafClass),
        style: context.text.headlineSmall,
        textAlign: TextAlign.center,
      ),
      Text(t.healthyNoSigns, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      _Confidence(best.confidence),
      _checkLine(context),
      IconLine(Icons.visibility, t.healthyTip),
    ];
  }

  List<Widget> _disease(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final best = analysis.prediction.best;
    final language = Localizations.localeOf(context).languageCode;
    final crop =
        ref
            .watch(contentProvider)
            .value
            ?.cropName(best.leafClass.cropId, language) ??
        best.leafClass.cropId;
    return [
      Text(crop, style: context.text.titleMedium),
      Text(
        _className(context, ref, best.leafClass),
        style: context.text.headlineSmall,
      ),
      const SizedBox(height: 8),
      _Confidence(best.confidence),
      _checkLine(context),
      const SizedBox(height: 8),
      Card(
        child: ListTile(
          leading: const Icon(Icons.speed, color: AppColors.green),
          title: Text(t.severityTitle, style: context.text.titleMedium),
          subtitle: Text(_severity(context, analysis.server)),
        ),
      ),
    ];
  }

  String _severity(BuildContext context, ServerAnalysis? server) {
    final t = context.t;
    final percent = server?.severityPercent;
    if (percent != null) {
      // Below 10% one decimal is shown, so that a few small spots do not become "0%".
      return t.severityPercent(percent.toStringAsFixed(percent < 10 ? 1 : 0));
    }
    return switch (server?.severityReason) {
      'not_measurable' => t.severityCurl,
      'leaf_not_found' => t.severityNoLeaf,
      _ => t.severityOffline,
    };
  }

  Widget _checkLine(BuildContext context) =>
      analysis.outcome == ResultOutcome.crossChecked
      ? IconLine(Icons.verified, context.t.crossChecked)
      : IconLine(Icons.smartphone, context.t.notCrossChecked);

  String _className(BuildContext context, WidgetRef ref, DiseaseClass c) =>
      _name(context, ref, c.cropId, c.diseaseId);

  String _name(
    BuildContext context,
    WidgetRef ref,
    String cropId,
    String? diseaseId,
  ) {
    final language = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).value;
    return diseaseId == null
        ? context.t.healthyCrop(content?.cropName(cropId, language) ?? cropId)
        : content?.diseaseName(diseaseId, language) ?? diseaseId;
  }
}

class _Confidence extends StatelessWidget {
  const _Confidence(this.value);

  final double value;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(context.t.confidence),
          // Rounded down, so that 99.6% is never shown as 100%.
          Text('${(value * 100).floor()}%', style: context.text.titleMedium),
        ],
      ),
      ExcludeSemantics(
        child: TweenAnimationBuilder(
          tween: Tween(begin: 0.0, end: value),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, shown, _) => LinearProgressIndicator(
            value: shown,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    ],
  );
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.title,
    required this.confidence,
    required this.diseaseId,
  });

  final String title;
  final double confidence;
  final String? diseaseId;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: diseaseId == null
          ? null
          : () => context.push('/home/disease/$diseaseId'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: context.text.titleMedium)),
                if (diseaseId != null) const Icon(Icons.chevron_right),
              ],
            ),
            _Confidence(confidence),
          ],
        ),
      ),
    ),
  );
}
