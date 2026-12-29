import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';

/// PID2 (LV-01). The first screen of a new installation.
class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  String _selected = 'ur';

  @override
  Widget build(BuildContext context) {
    // Both languages are always shown, because the user has not chosen yet.
    return Localizations.override(
      context: context,
      locale: Locale(_selected),
      child: Directionality(
        textDirection: _selected == 'ur'
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: Builder(
          builder: (context) => AppPage(
            buttons: [
              FilledButton(
                onPressed: () =>
                    ref.read(appStateProvider.notifier).setLanguage(_selected),
                child: Text(context.t.continueButton),
              ),
            ],
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: Logo(),
              ),
              const SizedBox(height: 16),
              const Text(
                'اپنی زبان منتخب کریں',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'NotoNastaliqUrdu',
                  fontSize: 24,
                  height: 2,
                ),
              ),
              Text(
                'Choose your language',
                textDirection: TextDirection.ltr,
                style: context.text.headlineSmall,
              ),
              const SizedBox(height: 24),
              RadioGroup<String>(
                groupValue: _selected,
                onChanged: (value) => setState(() => _selected = value!),
                child: const Column(
                  spacing: 12,
                  children: [
                    Card(
                      child: RadioListTile(
                        value: 'ur',
                        title: Text(
                          'اردو',
                          style: TextStyle(
                            fontFamily: 'NotoNastaliqUrdu',
                            height: 2,
                          ),
                        ),
                      ),
                    ),
                    Card(
                      child: RadioListTile(value: 'en', title: Text('English')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(context.t.languageLater, style: context.text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
