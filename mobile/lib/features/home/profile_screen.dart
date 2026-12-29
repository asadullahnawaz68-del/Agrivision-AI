import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/content.dart';
import '../../data/districts.dart';
import '../../widgets/common.dart';
import '../account/account_actions.dart';
import '../account/account_fields.dart';

/// PID64 and PID65 (AM-05): name, district, main crops and language.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with AccountActions {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  String? _district;
  Set<String> _crops = {};

  @override
  void initState() {
    super.initState();
    if (ref.read(appStateProvider).value?.session case SignedIn(
      :final profile,
    )) {
      _name.text = profile.name;
      _district = profile.district;
      _crops = profile.mainCrops.toSet();
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await run(() async {
      await app.updateProfile({
        'name': _name.text.trim(),
        'district': _district,
        'main_crops': _crops.toList(),
      });
      if (mounted) context.showMessage(context.t.profileSaved);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final session = ref.watch(appStateProvider).value?.session;
    if (session is! SignedIn) return const Scaffold();
    final language = Localizations.localeOf(context).languageCode;
    final districts = ref.watch(districtsProvider).value ?? const <District>[];
    return AppPage(
      title: t.profileTitle,
      buttons: [BusyButton(label: t.saveChanges, onPressed: _save)],
      children: [
        errorBanner,
        if (session.profile.contact case final contact?)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text('\u2066$contact\u2069'),
          ),
        Form(key: _form, child: NameField(_name)),
        const SizedBox(height: 20),
        if (districts.isNotEmpty)
          DropdownButtonFormField<String>(
            initialValue: districts.any((d) => d.id == _district)
                ? _district
                : null,
            isExpanded: true,
            menuMaxHeight: 420,
            decoration: InputDecoration(
              labelText: t.district,
              helperText: t.districtHelp,
              prefixIcon: const Icon(Icons.place),
            ),
            hint: Text(t.chooseDistrict),
            items: [
              for (final district in districts)
                DropdownMenuItem(
                  value: district.id,
                  child: Text(
                    language == 'ur' ? district.nameUr : district.nameEn,
                  ),
                ),
            ],
            onChanged: (id) => setState(() => _district = id),
          ),
        const SizedBox(height: 20),
        Text(t.mainCrops, style: context.text.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // The crops of phase 2 too: a farmer may already grow them.
            for (final crop in ref.watch(cropsProvider).value ?? const <Crop>[])
              FilterChip(
                label: Text(crop.name(language)),
                selected: _crops.contains(crop.id),
                onSelected: (selected) => setState(
                  () => selected ? _crops.add(crop.id) : _crops.remove(crop.id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.settingsLanguage),
          trailing: const LanguageToggle(),
        ),
        const Divider(height: 32),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => context.push('/home/delete-account'),
          icon: const Icon(Icons.delete_forever),
          label: Text(t.deleteAccount),
        ),
      ],
    );
  }
}
