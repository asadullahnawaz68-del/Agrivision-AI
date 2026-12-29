import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/app_state.dart';
import '../../core/providers.dart';
import '../../data/content.dart';
import '../../data/database.dart';
import '../../widgets/common.dart';
import '../capture/preview_screen.dart';
import 'guest_banner.dart';

final scansProvider = StreamProvider<List<Scan>>(
  (ref) => ref.watch(databaseProvider).watchScans(ref.watch(scanOwnerProvider)),
);

/// The photos saved on this phone (AM-03). The full history is DH-01 in Sprint 3.
class ScansScreen extends ConsumerWidget {
  const ScansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scans = ref.watch(scansProvider).value ?? const <Scan>[];
    final crops = ref.watch(cropsProvider).value ?? const <Crop>[];
    final language = Localizations.localeOf(context).languageCode;
    final names = {for (final crop in crops) crop.id: crop.name(language)};
    final date = DateFormat.yMMMd(language).add_jm();
    return AppPage(
      title: context.t.myScans,
      children: [
        if (ref.watch(appStateProvider).value?.session is GuestSession)
          const GuestBanner(),
        const SizedBox(height: 12),
        if (scans.isEmpty) Text(context.t.noScans, textAlign: TextAlign.center),
        for (final scan in scans)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(scan.photoPath),
                  width: 56,
                  height: 56,
                  cacheWidth: 168,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                ),
              ),
              title: Text(names[scan.cropId] ?? scan.cropId),
              subtitle: Text(date.format(scan.createdAt)),
            ),
          ),
      ],
    );
  }
}
