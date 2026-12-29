import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_state.dart';
import '../../widgets/common.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.watch(appStateProvider).value?.session;
    return AppPage(
      title: t.settings,
      buttons: [
        if (session is GuestSession)
          FilledButton(
            onPressed: () => context.push('/sign-up'),
            child: Text(t.createAccount),
          ),
        if (session is SignedIn)
          BusyButton(
            label: t.logOut,
            outlined: true,
            onPressed: ref.read(appStateProvider.notifier).logOut,
          ),
      ],
      children: [
        ListTile(
          leading: const Icon(Icons.person),
          title: Text(
            session is SignedIn ? session.profile.name : t.guestAccount,
          ),
          subtitle: session is SignedIn && session.profile.contact != null
              ? Text('\u2066${session.profile.contact}\u2069')
              : null,
          trailing: session is SignedIn
              ? const Icon(Icons.chevron_right)
              : null,
          onTap: session is SignedIn
              ? () => context.push('/home/profile')
              : null,
        ),
        ListTile(
          leading: const Icon(Icons.translate),
          title: Text(t.settingsLanguage),
          trailing: const LanguageToggle(),
        ),
        ListTile(
          leading: const Icon(Icons.help),
          title: Text(t.settingsOnboarding),
          onTap: () => context.push('/home/how-it-works'),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library),
          title: Text(t.photoGuide),
          onTap: () => context.push('/home/photo-guide'),
        ),
        ListTile(
          leading: const Icon(Icons.policy),
          title: Text(t.termsTitle),
          onTap: () => context.push('/home/terms'),
        ),
      ],
    );
  }
}
