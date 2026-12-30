import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/content.dart';
import '../../widgets/app_tabs.dart';
import '../../widgets/common.dart';
import '../../widgets/disease_photo.dart';
import '../../widgets/reveal.dart';

/// All diseases the app can name, by crop. Works offline. Each one opens PID31 (DD-04).
class DiseasesScreen extends ConsumerStatefulWidget {
  const DiseasesScreen({super.key, this.crop});

  /// Shows only this crop at first.
  final String? crop;

  @override
  ConsumerState<DiseasesScreen> createState() => _DiseasesScreenState();
}

class _DiseasesScreenState extends ConsumerState<DiseasesScreen> {
  late String? _crop = widget.crop;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final language = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).value;
    final diseases = [
      for (final disease in content?.diseases.values ?? const <Disease>[])
        if (disease.active && (_crop == null || disease.cropId == _crop))
          disease,
    ];
    return AppPage(
      title: t.diseaseGuide,
      tab: AppTab.diseases,
      children: [
        Text(t.diseaseGuideText),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (id, name) in [
              (null, t.allCrops),
              for (final crop in content?.crops ?? const <Crop>[])
                if (crop.active) (crop.id, crop.name(language)),
            ])
              ChoiceChip(
                label: Text(name),
                selected: _crop == id,
                onSelected: (_) => setState(() => _crop = id),
              ),
          ],
        ),
        const SizedBox(height: 12),
        for (final (i, disease) in diseases.indexed)
          Reveal(
            key: ValueKey(disease.id),
            order: i.clamp(0, 5),
            child: Card(
              margin: const EdgeInsets.only(bottom: 12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/home/disease/${disease.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    spacing: 14,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 92,
                          height: 104,
                          child: DiseasePhoto(disease.id),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              disease.name(language),
                              style: context.text.titleMedium,
                            ),
                            Text(
                              content!.cropName(disease.cropId, language),
                              style: context.text.bodySmall,
                            ),
                            Text(
                              disease.symptoms(language),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
