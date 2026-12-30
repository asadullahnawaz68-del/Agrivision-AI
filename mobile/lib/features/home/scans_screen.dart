import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/app_state.dart';
import '../../core/providers.dart';
import '../../data/content.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_tabs.dart';
import '../../widgets/common.dart';
import '../../widgets/reveal.dart';
import '../analysis/analysis_providers.dart';
import '../analysis/leaf_analysis.dart';
import 'guest_banner.dart';

final scansProvider = StreamProvider<List<Scan>>(
  (ref) => ref.watch(databaseProvider).watchScans(ref.watch(scanOwnerProvider)),
);

/// The scans saved on this phone (AM-03). The full history is DH-01 in Sprint 3.
class ScansScreen extends ConsumerWidget {
  const ScansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final scans = ref.watch(scansProvider).value;
    return AppPage(
      title: t.myScans,
      tab: AppTab.scans,
      children: [
        if (ref.watch(appStateProvider).value?.session is GuestSession) ...[
          const GuestBanner(),
          const SizedBox(height: 16),
        ],
        if (scans != null && scans.isEmpty)
          Reveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                const IconHero(Icons.photo_library),
                Text(
                  t.noScans,
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge,
                ),
                Text(t.noScansText, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: () => context.push('/home/scan'),
                  icon: const Icon(Icons.photo_camera),
                  label: Text(t.openCamera),
                ),
              ],
            ),
          ),
        for (final scan in scans ?? const <Scan>[]) ScanTile(scan),
      ],
    );
  }
}

/// One saved scan: its photo, what was found and when.
class ScanTile extends ConsumerWidget {
  const ScanTile(this.scan, {super.key});

  final Scan scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).value;
    // The Urdu data has no words for am and pm, so Urdu shows 24 hours.
    final day = DateFormat.yMMMd(language);
    final date = language == 'ur' ? day.add_Hm() : day.add_jm();
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(scan.photoPath),
            width: 56,
            height: 56,
            cacheWidth: 168,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
          ),
        ),
        title: Text(
          _title(context.t, content, language),
          style: context.text.titleMedium,
        ),
        subtitle: Text(
          date.format(scan.createdAt),
          style: context.text.bodySmall,
        ),
      ),
    );
  }

  String _title(AppText t, Content? content, String language) {
    final crop = content?.cropName(scan.cropId, language) ?? scan.cropId;
    const unsure = {ResultOutcome.uncertain, ResultOutcome.disagreement};
    if (scan.outcome == null) return crop;
    if (unsure.any((o) => o.name == scan.outcome)) {
      return '$crop: ${t.uncertain}';
    }
    final disease = scan.diseaseId;
    if (disease == null) return t.healthyCrop(crop);
    return '$crop: ${content?.diseaseName(disease, language) ?? disease}';
  }
}
