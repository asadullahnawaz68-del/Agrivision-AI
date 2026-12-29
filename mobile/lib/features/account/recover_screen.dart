import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/validators.dart';
import '../../data/auth_gateway.dart';
import '../../widgets/common.dart';
import 'account_actions.dart';
import 'account_fields.dart';

/// PID12: a reset link for email users, a new code for phone users (AM-04).
class RecoverScreen extends ConsumerStatefulWidget {
  const RecoverScreen({super.key});

  @override
  ConsumerState<RecoverScreen> createState() => _RecoverScreenState();
}

class _RecoverScreenState extends ConsumerState<RecoverScreen>
    with AccountActions {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  var _type = ContactType.email;
  String? _sentTo;

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await run(() async {
      if (_type == ContactType.phone) {
        final phone = toPakistaniMobile(_phone.text)!;
        if (!await api.isRegistered(phone: phone)) {
          throw const AuthFailure(AuthError.phoneUnknown);
        }
        if (mounted) context.push('/otp', extra: (phone: phone, name: null));
        return;
      }
      final email = _email.text.trim();
      // Firebase itself no longer says whether an email is registered.
      if (!await api.isRegistered(email: email)) {
        throw const AuthFailure(AuthError.emailUnknown);
      }
      await auth.sendPasswordReset(email);
      if (mounted) setState(() => _sentTo = email);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final sentTo = _sentTo;
    if (sentTo != null) {
      return AppPage(
        title: t.recoveryTitle,
        buttons: [
          FilledButton(
            onPressed: () => context.pop(),
            child: Text(t.backToLogIn),
          ),
        ],
        children: [
          const IconHero(Icons.mark_email_read),
          Text(t.resetSentTitle, style: context.text.headlineSmall),
          const SizedBox(height: 8),
          Text(t.resetSentText(sentTo)),
        ],
      );
    }
    return AppPage(
      title: t.recoveryTitle,
      buttons: [
        BusyButton(
          label: _type == ContactType.phone ? t.sendCode : t.sendResetLink,
          onPressed: _submit,
        ),
      ],
      children: [
        errorBanner,
        Text(t.recoveryText),
        const SizedBox(height: 20),
        ContactTabs(
          selected: _type,
          onChanged: (type) => setState(() {
            _type = type;
            error = null;
          }),
        ),
        const SizedBox(height: 20),
        Form(
          key: _form,
          child: _type == ContactType.phone
              ? PhoneField(_phone)
              : EmailField(_email),
        ),
      ],
    );
  }
}
