import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/api_client.dart';
import '../../widgets/common.dart';
import 'account_actions.dart';

/// PID10: waits until the link in the email was opened (AM-01).
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, required this.email, this.name});

  final String email;
  final String? name;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with AccountActions {
  Future<void> _check() => run(() async {
    if (!await auth.isEmailVerified()) {
      throw const ApiFailure(403, 'email_not_verified');
    }
    await enter(name: widget.name);
  });

  Future<void> _resend() => run(() async {
    await auth.sendVerificationLink();
    if (mounted) context.showMessage(context.t.sent);
  });

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppPage(
      title: t.email,
      buttons: [
        BusyButton(label: t.verifyEmailOpened, onPressed: _check),
        BusyButton(label: t.resendEmail, onPressed: _resend, outlined: true),
      ],
      children: [
        errorBanner,
        const IconHero(Icons.mark_email_unread),
        Text(t.verifyEmailTitle, style: context.text.headlineSmall),
        const SizedBox(height: 8),
        Text(t.verifyEmailText(widget.email)),
      ],
    );
  }
}
