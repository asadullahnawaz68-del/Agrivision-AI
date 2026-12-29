import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leaf_checks/leaf_checks.dart';

import '../../core/app_state.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/content.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/common.dart';
import '../../widgets/crop_tiles.dart';
import '../home/guest_banner.dart';
import 'photo_actions.dart';

/// PID24 and PID25: tells the farmer what is wrong and how to fix it (IC-03, IC-04).
/// An accepted leaf comes here only when the app was built without a detection model.
class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key, required this.photo, required this.decision});

  final Uint8List photo;
  final LeafPhotoDecision decision;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final decision = this.decision;
    return switch (decision) {
      PoorQuality(:final problem) => _page(
        context,
        ref,
        ok: false,
        title: _title(t, problem),
        children: [
          Text(_text(t, problem), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          for (final (icon, tip) in _tips(t, problem)) IconLine(icon, tip),
        ],
      ),
      NotSupportedLeaf() => _page(
        context,
        ref,
        ok: false,
        title: t.notLeafTitle,
        children: [
          Text(t.notLeafText, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(t.supportedCrops, style: context.text.titleMedium),
          const SizedBox(height: 8),
          const CropTiles(),
        ],
      ),
      LeafAccepted() => _page(
        context,
        ref,
        ok: true,
        title: t.acceptedTitle,
        children: [
          Text(
            t.acceptedCrop(
              _cropName(context, ref, decision.cropId),
              (decision.confidence * 100).floor(),
            ),
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(t.detectorMissing, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          if (ref.watch(appStateProvider).value?.session is GuestSession)
            const GuestBanner(),
        ],
      ),
      LeafModelMissing() => _page(
        context,
        ref,
        ok: false,
        title: t.modelMissingTitle,
        children: [Text(t.modelMissingText, textAlign: TextAlign.center)],
      ),
    };
  }

  Widget _page(
    BuildContext context,
    WidgetRef ref, {
    required bool ok,
    required String title,
    required List<Widget> children,
  }) {
    final t = context.t;
    return AppPage(
      title: t.photoCheckTitle,
      buttons: ok
          ? [
              FilledButton(
                onPressed: () => context.go('/home'),
                child: Text(t.backHome),
              ),
            ]
          : [
              // Goes back to the camera, or to the page where the gallery was opened.
              FilledButton(
                onPressed: () => context.go('/home/scan'),
                child: Text(t.retake),
              ),
              BusyButton(
                label: t.chooseAnother,
                outlined: true,
                onPressed: () => pickFromGallery(context, ref),
              ),
            ],
      children: [
        Center(
          child: Badge(
            backgroundColor: ok ? AppColors.green : AppColors.danger,
            label: Icon(
              ok ? Icons.check : Icons.priority_high,
              color: Colors.white,
            ),
            largeSize: 40,
            alignment: AlignmentDirectional.bottomEnd,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.memory(
                photo,
                width: 180,
                height: 180,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: context.text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  String _cropName(BuildContext context, WidgetRef ref, String id) {
    final crops = ref.watch(cropsProvider).value ?? const <Crop>[];
    final language = Localizations.localeOf(context).languageCode;
    for (final crop in crops) {
      if (crop.id == id) return crop.name(language);
    }
    return id;
  }

  String _title(AppText t, QualityProblem problem) => switch (problem) {
    QualityProblem.blurry => t.blurryTitle,
    QualityProblem.tooDark => t.darkTitle,
    QualityProblem.tooBright => t.brightTitle,
  };

  String _text(AppText t, QualityProblem problem) => switch (problem) {
    QualityProblem.blurry => t.blurryText,
    QualityProblem.tooDark => t.darkText,
    QualityProblem.tooBright => t.brightText,
  };

  List<(IconData, String)> _tips(AppText t, QualityProblem problem) =>
      switch (problem) {
        QualityProblem.blurry => [
          (Icons.back_hand, t.blurryTip1),
          (Icons.touch_app, t.blurryTip2),
          (Icons.straighten, t.blurryTip3),
        ],
        QualityProblem.tooDark => [
          (Icons.wb_sunny, t.darkTip1),
          (Icons.flash_on, t.darkTip2),
          (Icons.person_off, t.darkTip3),
        ],
        QualityProblem.tooBright => [
          (Icons.umbrella, t.brightTip1),
          (Icons.flash_off, t.brightTip2),
          (Icons.brightness_high, t.brightTip3),
        ],
      };
}
