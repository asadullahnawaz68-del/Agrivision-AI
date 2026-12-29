import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/common.dart';
import 'account_actions.dart';
import 'account_fields.dart';

/// Asks for the name when the phone or email is verified but there is no profile yet.
/// Without it, someone who closed the app during sign-up could never get in.
class FinishScreen extends ConsumerStatefulWidget {
  const FinishScreen({super.key});

  @override
  ConsumerState<FinishScreen> createState() => _FinishScreenState();
}

class _FinishScreenState extends ConsumerState<FinishScreen>
    with AccountActions {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_form.currentState!.validate()) {
      await run(() => enter(name: _name.text));
    }
  }

  Future<void> _cancel() async {
    await app.logOut();
    if (mounted) context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppPage(
      title: t.createAccount,
      buttons: [
        BusyButton(label: t.createAccount, onPressed: _submit),
        TextButton(onPressed: _cancel, child: Text(t.cancel)),
      ],
      children: [
        errorBanner,
        Text(t.finishTitle, style: context.text.headlineSmall),
        Text(t.finishText),
        const SizedBox(height: 20),
        Form(key: _form, child: NameField(_name)),
      ],
    );
  }
}
