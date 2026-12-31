import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/validators.dart';
import '../../data/auth_gateway.dart';
import '../../widgets/common.dart';
import '../../widgets/sheet_page.dart';
import '../../widgets/wheat_field.dart';
import 'account_actions.dart';
import 'account_fields.dart';

/// PID11 (AM-02).
class LogInScreen extends ConsumerStatefulWidget {
  const LogInScreen({super.key});

  @override
  ConsumerState<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends ConsumerState<LogInScreen> with AccountActions {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _type = ContactType.phone;
  bool _passwordShown = false;

  @override
  void dispose() {
    for (final c in [_phone, _email, _password]) {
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
    if (!await api.isRegistered(phone: phone)) {
      throw const AuthFailure(AuthError.phoneUnknown);
    }
    if (mounted) context.push('/otp', extra: (phone: phone, name: null));
  }

  Future<void> _withEmail() async {
    final email = _email.text.trim();
    await auth.signInWithEmail(email, _password.text);
    if (await auth.isEmailVerified()) {
      return enter();
    }
    try {
      await auth.sendVerificationLink();
    } on AuthFailure catch (e) {
      // Too many requests: an earlier link is already in the inbox.
      if (e.error != AuthError.tooManyRequests) rethrow;
    }
    if (mounted) {
      context.push('/verify-email', extra: (email: email, name: null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return SheetPage(
      pictureShare: 0.32,
      picture: WheatField(morning: _passwordShown),
      header: Align(
        alignment: AlignmentDirectional.topStart,
        child: Row(
          spacing: 8,
          children: [
            const BackButton(color: Colors.white),
            Expanded(
              child: Text(
                t.logIn,
                style: context.text.headlineSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      buttons: [
        BusyButton(
          label: _type == ContactType.phone ? t.sendCode : t.logIn,
          onPressed: _submit,
        ),
        OutlinedButton(
          onPressed: () => context.pushReplacement('/sign-up'),
          child: Text(t.newHere),
        ),
      ],
      sheet: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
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
                if (_type == ContactType.phone)
                  PhoneField(_phone)
                else ...[
                  EmailField(_email),
                  PasswordField(
                    _password,
                    onShown: (shown) => setState(() => _passwordShown = shown),
                    validator: (value) =>
                        value.isEmpty ? t.errorPasswordEmpty : null,
                  ),
                ],
                TextButton(
                  onPressed: () => context.push('/recover'),
                  child: Text(t.forgotPassword),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
