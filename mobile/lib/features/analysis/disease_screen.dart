import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/disease_photo.dart';

/// PID31 (DD-04): symptoms, cause and spread with their source, from the phone.
class DiseaseScreen extends ConsumerWidget {
  const DiseaseScreen({super.key, required this.diseaseId});

  final String diseaseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final language = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).value;
    final disease = content?.diseases[diseaseId];
    final parts = [
      if (disease != null)
        for (final (icon, title, text) in [
          (Icons.visibility, t.symptoms, disease.symptoms(language)),
          (Icons.coronavirus, t.cause, disease.cause(language)),
          (Icons.air, t.spread, disease.spread(language)),
        ])
          if (text.isNotEmpty) (icon, title, text),
    ];
    return AppPage(
      title: t.aboutDisease,
      children: [
        if (disease != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(height: 220, child: DiseasePhoto(diseaseId)),
          ),
          Text(t.examplePhoto, style: context.text.bodySmall),
          const SizedBox(height: 8),
          Text(disease.name(language), style: context.text.headlineSmall),
          Text(content!.cropName(disease.cropId, language)),
        ],
        const SizedBox(height: 12),
        if (content != null && parts.isEmpty) Text(t.noDescription),
        for (final (icon, title, text) in parts) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Icon(icon),
                      Expanded(
                        child: Text(title, style: context.text.titleMedium),
                      ),
                    ],
                  ),
                  Text(text),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (parts.isNotEmpty) ...[
          Text(t.sources, style: context.text.titleMedium),
          for (final id in disease!.sourceIds)
            if (content!.sources[id] case final source?)
              // Titles and links are in English, also in the Urdu app.
              LeftToRight(
                child: ListTile(
                  leading: const Icon(Icons.menu_book),
                  title: Text(source.title),
                  subtitle: SelectableText(
                    [
                      '${source.organisation}, ${source.year}',
                      ?source.url,
                    ].join('\n'),
                  ),
                ),
              ),
        ],
      ],
    );
  }
}
