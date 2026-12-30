import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_state.dart';
import '../../widgets/app_tabs.dart';
import '../../widgets/common.dart';
import '../../widgets/profile_circle.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.watch(appStateProvider).value?.session;
    return AppPage(
      title: t.settings,
      tab: AppTab.settings,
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
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: ProfileCircle(
              name: session is SignedIn ? session.profile.name : null,
            ),
            title: Text(
              session is SignedIn ? session.profile.name : t.guestAccount,
              style: context.text.titleLarge,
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
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.translate),
                // Under each other when the letters are large.
                title: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [Text(t.settingsLanguage), const LanguageToggle()],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.help),
                title: Text(t.settingsOnboarding),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/home/how-it-works'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(t.photoGuide),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/home/photo-guide'),
              ),
              ListTile(
                leading: const Icon(Icons.policy),
                title: Text(t.termsTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/home/terms'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
