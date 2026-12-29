import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../account/account_actions.dart';

/// PID70 (AM-06): says what is deleted and asks for a confirmation. Afterwards the router
/// opens the welcome screen by itself, because nobody is signed in any more.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen>
    with AccountActions {
  bool _confirmed = false;

  Future<void> _delete() async {
    final messenger = ScaffoldMessenger.of(context);
    final deleted = context.t.accountDeleted;
    await run(() async {
      await app.deleteAccount();
      messenger.showSnackBar(SnackBar(content: Text(deleted)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppPage(
      title: t.deleteAccount,
      buttons: [
        FilledButtonTheme(
          data: FilledButtonThemeData(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger)
                .merge(Theme.of(context).filledButtonTheme.style),
          ),
          child: _confirmed
              ? BusyButton(label: t.deleteAccount, onPressed: _delete)
              : FilledButton(onPressed: null, child: Text(t.deleteAccount)),
        ),
        OutlinedButton(
          onPressed: () => context.pop(),
          child: Text(t.keepAccount),
        ),
      ],
      children: [
        errorBanner,
        Text(t.deleteTitle, style: context.text.headlineSmall),
        const SizedBox(height: 8),
        Text(t.deleteText),
        const SizedBox(height: 8),
        IconLine(Icons.person_off, t.deleteProfile),
        IconLine(Icons.photo_library, t.deleteScans),
        IconLine(Icons.feedback, t.deleteFeedback),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _confirmed,
          onChanged: (value) => setState(() => _confirmed = value!),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t.deleteConfirm),
        ),
      ],
    );
  }
}
