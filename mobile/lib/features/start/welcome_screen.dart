import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/leaf_stage.dart';
import '../../widgets/logo.dart';
import '../../widgets/sheet_page.dart';

/// PID7: sign up, log in or continue as guest (AM-01, AM-02, AM-03).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return SheetPage(
      pictureShare: 0.4,
      picture: const NightBackground(
        child: LeafStage(pose: LeafPose(scale: 0.98, y: 0.08), scanning: true),
      ),
      header: const Align(
        alignment: Alignment.topCenter,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Logo(size: 44, color: Colors.white),
            LanguageToggle(onDark: true),
          ],
        ),
      ),
      buttons: [
        FilledButton(
          onPressed: () => context.push('/sign-up'),
          child: Text(t.signUp),
        ),
        OutlinedButton(
          onPressed: () => context.push('/log-in'),
          child: Text(t.logIn),
        ),
        TextButton(
          onPressed: ref.read(appStateProvider.notifier).continueAsGuest,
          child: Text(t.continueAsGuest),
        ),
        Text(
          t.guestNote,
          style: context.text.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
      sheet: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
        children: [
          Text(t.welcomeTitle, style: context.text.headlineSmall),
          const SizedBox(height: 8),
          Text(t.welcomeText, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}
