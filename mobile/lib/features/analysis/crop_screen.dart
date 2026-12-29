import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/content.dart';
import '../../widgets/common.dart';
import 'analysis_providers.dart';

/// PID16 (IC-05): the farmer can choose the crop before the photo, but does not have to.
class CropScreen extends ConsumerWidget {
  const CropScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final language = Localizations.localeOf(context).languageCode;
    final choices = <(String?, String)>[
      (null, t.detectCrop),
      for (final crop in ref.watch(cropsProvider).value ?? const <Crop>[])
        if (crop.active) (crop.id, crop.name(language)),
    ];
    return AppPage(
      title: t.cropLabel,
      children: [
        Text(t.whichCrop, style: context.text.headlineSmall),
        Text(t.whichCropText),
        const SizedBox(height: 12),
        RadioGroup<String?>(
          groupValue: ref.watch(selectedCropProvider),
          onChanged: (crop) {
            ref.read(selectedCropProvider.notifier).choose(crop);
            context.pop();
          },
          child: Column(
            children: [
              for (final (id, name) in choices)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  clipBehavior: Clip.antiAlias,
                  child: RadioListTile<String?>(
                    value: id,
                    toggleable: false,
                    title: Text(name),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shows the chosen crop and opens [CropScreen].
class CropChip extends ConsumerWidget {
  const CropChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final id = ref.watch(selectedCropProvider);
    final name = id == null
        ? context.t.detectCrop
        : ref.watch(contentProvider).value?.cropName(id, language) ?? id;
    return ActionChip(
      avatar: const Icon(Icons.grass),
      label: Text(name),
      tooltip: context.t.whichCrop,
      onPressed: () => context.push('/home/crop'),
    );
  }
}
