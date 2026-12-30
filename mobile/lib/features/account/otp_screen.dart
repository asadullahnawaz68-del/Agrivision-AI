import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/validators.dart';
import '../../data/auth_gateway.dart';
import '../../widgets/common.dart';
import 'account_actions.dart';

/// PID9: sends the SMS code and checks it (AM-01, AM-02, AM-04).
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.phone, this.name});

  final String phone;

  /// Given at sign-up. Null when an existing user logs in.
  final String? name;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> with AccountActions {
  static const _wait = 45;

  final _code = TextEditingController();
  Timer? _timer;
  int _seconds = 0;
  bool _sent = false;
  bool _verified = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _send());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() => run(() async {
    _startTimer();
    try {
      await auth.sendCode(
        widget.phone,
        onAutoVerified: () {
          _verified = true;
          if (mounted) run(() => enter(name: widget.name));
        },
      );
      if (mounted) setState(() => _sent = true);
    } on AuthFailure {
      // Nothing was sent, so there is nothing to wait for.
      _timer?.cancel();
      if (mounted) setState(() => _seconds = 0);
      rethrow;
    }
  });

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = _wait);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds--);
      if (_seconds == 0) timer.cancel();
    });
  }

  Future<void> _verify() => run(() async {
    // After a network error in the second step, the code must not be used again.
    if (!_verified) {
      final code = toSmsCode(_code.text);
      if (code == null) throw const AuthFailure(AuthError.wrongCode);
      await auth.verifyCode(code);
      _verified = true;
    }
    await enter(name: widget.name);
  });

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppPage(
      title: t.otpVerify,
      buttons: [BusyButton(label: t.otpVerify, onPressed: _verify)],
      children: [
        errorBanner,
        Text(t.otpTitle, style: context.text.headlineSmall),
        // The marks keep the plus sign on the left side of the number in Urdu.
        if (_sent) Text(t.otpSentTo('\u2066${widget.phone}\u2069')),
        const SizedBox(height: 20),
        LeftToRight(
          child: TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            autofillHints: const [AutofillHints.oneTimeCode],
            style: context.text.headlineSmall?.copyWith(letterSpacing: 16),
          ),
        ),
        TextButton(
          onPressed: _seconds == 0 ? _send : null,
          child: Text(_seconds == 0 ? t.resendCode : t.resendIn(_seconds)),
        ),
      ],
    );
  }
}
