import 'package:material_ui/material_ui.dart';

import '../../core/validators.dart';
import '../../widgets/common.dart';

/// The fields shared by the sign-up, log-in and recovery screens.
class NameField extends StatelessWidget {
  const NameField(this.controller, {super.key});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    textCapitalization: TextCapitalization.words,
    autofillHints: const [AutofillHints.name],
    decoration: InputDecoration(
      labelText: context.t.fullName,
      prefixIcon: const Icon(Icons.person),
    ),
    validator: (value) => value!.trim().length < 2 ? context.t.errorName : null,
  );
}

class PhoneField extends StatelessWidget {
  const PhoneField(this.controller, {super.key});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.phone,
    textDirection: TextDirection.ltr,
    autofillHints: const [AutofillHints.telephoneNumber],
    decoration: InputDecoration(
      labelText: context.t.phoneNumber,
      hintText: '300 1234567',
      hintTextDirection: TextDirection.ltr,
      helperText: context.t.phoneHelp,
      prefixIcon: const Icon(Icons.phone),
    ),
    validator: (value) =>
        toPakistaniMobile(value!) == null ? context.t.errorPhone : null,
  );
}

class EmailField extends StatelessWidget {
  const EmailField(this.controller, {super.key});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.emailAddress,
    textDirection: TextDirection.ltr,
    autofillHints: const [AutofillHints.email],
    decoration: InputDecoration(
      labelText: context.t.email,
      prefixIcon: const Icon(Icons.mail),
    ),
    validator: (value) => isEmail(value!) ? null : context.t.errorEmail,
  );
}

class PasswordField extends StatefulWidget {
  const PasswordField(
    this.controller, {
    super.key,
    this.label,
    this.onShown,
    required this.validator,
  });

  final TextEditingController controller;
  final String? label;
  final ValueChanged<bool>? onShown;
  final String? Function(String value) validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  void _toggle() {
    setState(() => _hidden = !_hidden);
    widget.onShown?.call(!_hidden);
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(
      labelText: widget.label ?? context.t.password,
      prefixIcon: const Icon(Icons.lock),
      suffixIcon: IconButton(
        tooltip: context.t.showPassword,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            _hidden ? Icons.visibility : Icons.visibility_off,
            key: ValueKey(_hidden),
          ),
        ),
        onPressed: _toggle,
      ),
    ),
    validator: (value) => widget.validator(value!),
  );
}

enum ContactType { phone, email }

class ContactTabs extends StatelessWidget {
  const ContactTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ContactType selected;
  final ValueChanged<ContactType> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<ContactType>(
    expandedInsets: EdgeInsets.zero,
    segments: [
      ButtonSegment(value: ContactType.phone, label: Text(context.t.phone)),
      ButtonSegment(value: ContactType.email, label: Text(context.t.email)),
    ],
    selected: {selected},
    onSelectionChanged: (choice) => onChanged(choice.single),
  );
}
