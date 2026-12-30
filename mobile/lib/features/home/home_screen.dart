import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/crop_tiles.dart';
import '../../widgets/wheat_field.dart';
import '../analysis/crop_screen.dart';
import '../capture/photo_actions.dart';
import 'guest_banner.dart';

/// PID14 for guests and PID15 for registered users.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.watch(appStateProvider).value?.session;
    return AppPage(
      title: t.appName,
      actions: [
        IconButton(
          icon: const Icon(Icons.history),
          tooltip: t.myScans,
          onPressed: () => context.push('/home/scans'),
        ),
        IconButton(
          icon: const Icon(Icons.settings),
          tooltip: t.settings,
          onPressed: () => context.push('/home/settings'),
        ),
      ],
      children: [
        Text(
          session is SignedIn
              ? t.greetingName(session.profile.name)
              : t.greeting,
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 16),
        Card(
          color: AppColors.night,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Stack(
            children: [
              const Positioned.fill(child: WheatField()),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Text(
                      t.scanLeaf,
                      style: context.text.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      t.scanLeafText,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CropChip(),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.ink,
                      ),
                      onPressed: () => context.push('/home/scan'),
                      icon: const Icon(Icons.photo_camera),
                      label: Text(t.openCamera),
                    ),
                    OutlinedButtonTheme(
                      data: OutlinedButtonThemeData(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0xCC0A1F13),
                          side: const BorderSide(color: Colors.white),
                        ).merge(Theme.of(context).outlinedButtonTheme.style),
                      ),
                      child: BusyButton(
                        label: t.chooseFromGallery,
                        outlined: true,
                        onPressed: () => pickFromGallery(context, ref),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (session is GuestSession) ...[
          const GuestBanner(),
          const SizedBox(height: 16),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(t.supportedCrops, style: context.text.titleMedium),
                const CropTiles(showComingSoon: true),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
