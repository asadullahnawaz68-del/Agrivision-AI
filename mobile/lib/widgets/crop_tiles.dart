import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../core/theme.dart';
import '../data/content.dart';
import 'common.dart';

/// The supported crops with a picture, in the language of the app.
class CropTiles extends ConsumerWidget {
  const CropTiles({super.key, this.showComingSoon = false});

  final bool showComingSoon;

  static const _pictures = {'wheat', 'rice', 'cotton'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crops = ref.watch(cropsProvider).value ?? const <Crop>[];
    final language = Localizations.localeOf(context).languageCode;
    final later = [
      for (final crop in crops)
        if (!crop.active) crop.name(language),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            for (final crop in crops)
              if (crop.active)
                Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _pictures.contains(crop.id)
                          ? Image.asset(
                              'assets/images/${crop.id}.jpg',
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                            )
                          : const ColoredBox(
                              color: AppColors.greenLight,
                              child: SizedBox.square(
                                dimension: 72,
                                child: Icon(Icons.grass),
                              ),
                            ),
                    ),
                    Text(crop.name(language), style: context.text.titleMedium),
                  ],
                ),
          ],
        ),
        if (showComingSoon && later.isNotEmpty)
          Text(
            '${context.t.comingSoon}: ${later.join(language == 'ur' ? '، ' : ', ')}',
            style: context.text.bodySmall,
          ),
      ],
    );
  }
}
