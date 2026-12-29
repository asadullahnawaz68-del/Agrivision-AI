import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../../widgets/common.dart';

/// PID6 (OH-02). With [readOnly] it only shows the text, for the Settings screen.
class TermsScreen extends ConsumerStatefulWidget {
  const TermsScreen({super.key, this.readOnly = false});

  final bool readOnly;

  @override
  ConsumerState<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends ConsumerState<TermsScreen> {
  bool _accepted = false;
  bool _sharePhotos = false; // optional, so it is never ticked for the user

  Future<void> _decline() => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      content: Text(context.t.declinedMessage),
      actions: [
        SizedBox(
          width: 140,
          child: TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(context.t.close),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final sections = [
      (t.terms1Title, t.terms1Text),
      (t.terms2Title, t.terms2Text),
      (t.terms3Title, t.terms3Text),
      (t.terms4Title, t.terms4Text),
    ];
    return AppPage(
      title: t.termsTitle,
      actions: const [LanguageToggle()],
      buttons: widget.readOnly
          ? const []
          : [
              FilledButton(
                onPressed: _accepted
                    ? () => ref
                          .read(appStateProvider.notifier)
                          .acceptTerms(sharePhotos: _sharePhotos)
                    : null,
                child: Text(t.accept),
              ),
              TextButton(onPressed: _decline, child: Text(t.decline)),
            ],
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (title, text) in sections) ...[
                  Text(title, style: context.text.titleMedium),
                  Text(text),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
        if (!widget.readOnly) ...[
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _accepted,
            onChanged: (value) => setState(() => _accepted = value!),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(t.termsAcceptBox),
          ),
          CheckboxListTile(
            value: _sharePhotos,
            onChanged: (value) => setState(() => _sharePhotos = value!),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(t.termsShareBox),
          ),
        ],
      ],
    );
  }
}
