import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/validators.dart';
import '../../data/auth_gateway.dart';
import '../../widgets/common.dart';
import 'account_actions.dart';
import 'account_fields.dart';

/// PID8 (AM-01).
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen>
    with AccountActions {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _type = ContactType.phone;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await run(_type == ContactType.phone ? _withPhone : _withEmail);
  }

  Future<void> _withPhone() async {
    final phone = toPakistaniMobile(_phone.text)!;
    // Checked first, so that no SMS is paid for an account that already exists.
    if (await api.isRegistered(phone: phone)) {
      throw const AuthFailure(AuthError.alreadyRegistered);
    }
    if (mounted) context.push('/otp', extra: (phone: phone, name: _name.text));
  }

  Future<void> _withEmail() async {
    final email = _email.text.trim();
    await auth.createEmailAccount(email, _password.text);
    if (mounted) {
      context.push('/verify-email', extra: (email: email, name: _name.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppPage(
      title: t.createAccount,
      buttons: [
        BusyButton(
          label: _type == ContactType.phone ? t.sendCode : t.createAccount,
          onPressed: _submit,
        ),
        TextButton(
          onPressed: () => context.pushReplacement('/log-in'),
          child: Text(t.haveAccount),
        ),
      ],
      children: [
        errorBanner,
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
          child: Column(
            spacing: 16,
            children: [
              NameField(_name),
              if (_type == ContactType.phone)
                PhoneField(_phone)
              else ...[
                EmailField(_email),
                PasswordField(
                  _password,
                  validator: (value) =>
                      isGoodPassword(value) ? null : t.errorPassword,
                ),
                PasswordField(
                  _confirm,
                  label: t.confirmPassword,
                  validator: (value) =>
                      value == _password.text ? null : t.errorPasswordMatch,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
