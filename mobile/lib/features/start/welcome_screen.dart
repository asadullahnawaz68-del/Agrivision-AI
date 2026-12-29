import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';

/// PID7: sign up, log in or continue as guest (AM-01, AM-02, AM-03).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return AppPage(
      actions: const [LanguageToggle()],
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
      children: [
        const SizedBox(height: 24),
        const Center(child: Logo(size: 120)),
        const SizedBox(height: 24),
        Text(t.welcomeTitle, style: context.text.headlineSmall),
        const SizedBox(height: 8),
        Text(t.welcomeText),
      ],
    );
  }
}
