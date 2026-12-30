import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/api_client.dart';
import '../../data/content.dart';
import '../../data/database.dart';
import '../../data/districts.dart';
import '../../widgets/app_tabs.dart';
import '../../widgets/common.dart';
import '../../widgets/disease_photo.dart';
import '../../widgets/profile_circle.dart';
import '../../widgets/reveal.dart';
import '../../widgets/wheat_field.dart';
import '../analysis/crop_screen.dart';
import '../capture/photo_actions.dart';
import 'guest_banner.dart';
import 'scans_screen.dart';

/// PID14 for guests and PID15 for registered users. Everything here comes from the profile,
/// the scans on this phone and the disease guide. Nothing is an example.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.watch(appStateProvider).value?.session;
    final profile = session is SignedIn ? session.profile : null;
    final scans = ref.watch(scansProvider).value;
    final unfinished =
        profile != null &&
        (profile.district == null || profile.mainCrops.isEmpty);
    final sections = [
      if (session is GuestSession) const GuestBanner(),
      if (unfinished) _FinishProfile(profile),
      if (scans != null && scans.isEmpty) const _FirstScan(),
      if (scans != null && scans.isNotEmpty) ...[
        _Figures(scans),
        _RecentScans(scans),
      ],
      _Guide(profile?.mainCrops ?? const []),
      _Crops(profile?.mainCrops ?? const []),
      const _PhotoTip(),
    ];
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        bottomNavigationBar: const AppTabs(AppTab.home),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _Header(profile),
            for (final (i, section) in sections.indexed)
              Padding(
                key: ValueKey(section.runtimeType),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Reveal(order: i.clamp(0, 5), child: section),
              ),
            const SizedBox(height: 16),
            Text(
              t.decisionSupport,
              textAlign: TextAlign.center,
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// The field at sunrise, with the greeting and the way to a new scan.
class _Header extends ConsumerWidget {
  const _Header(this.profile);

  final UserProfile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final language = Localizations.localeOf(context).languageCode;
    final profile = this.profile;
    final district = [
      for (final d in ref.watch(districtsProvider).value ?? const <District>[])
        if (d.id == profile?.district) language == 'ur' ? d.nameUr : d.nameEn,
    ].firstOrNull;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: ColoredBox(
        color: AppColors.night,
        child: Stack(
          children: [
            const Positioned.fill(child: WheatField()),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 16,
                20,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    spacing: 14,
                    children: [
                      ProfileCircle(
                        name: profile?.name,
                        tooltip: profile == null
                            ? t.createAccount
                            : t.profileTitle,
                        onTap: () => context.push(
                          profile == null ? '/sign-up' : '/home/profile',
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile == null
                                  ? t.greeting
                                  : t.greetingName(profile.name),
                              style: context.text.titleLarge?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              [
                                ?district,
                                DateFormat.MMMMEEEEd(language)
                                    .format(DateTime.now()),
                              ].join('  •  '),
                              style: context.text.bodySmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    t.scanLeaf,
                    style: context.text.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.scanLeafText,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CropChip(),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.ink,
                    ),
                    onPressed: () => context.push('/home/scan'),
                    icon: const Icon(Icons.photo_camera),
                    label: Text(t.openCamera),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButtonTheme(
                    data: OutlinedButtonThemeData(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0xCC0A1F13),
                        side: const BorderSide(color: Colors.white),
                      ).merge(Theme.of(context).outlinedButtonTheme.style),
                    ),
                    child: BusyButton(
                      label: t.chooseFromGallery,
                      outlined: true,
                      onPressed: () => pickFromGallery(context, ref),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(child: Text(title, style: context.text.titleLarge)),
        if (onSeeAll != null)
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: onSeeAll,
            child: Text(context.t.seeAll),
          ),
      ],
    ),
  );
}

/// AM-05: a new account has only a name.
class _FinishProfile extends StatelessWidget {
  const _FinishProfile(this.profile);

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final done = [
      true,
      profile.district != null,
      profile.mainCrops.isNotEmpty,
    ].where((step) => step).length;
    return Card(
      color: const Color(0xFFFFF3D3),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/home/profile'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 14,
            children: [
              SizedBox.square(
                dimension: 48,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: done / 3,
                      strokeWidth: 5,
                      color: AppColors.green,
                      backgroundColor: Colors.white,
                    ),
                    Center(
                      child: MediaQuery.withNoTextScaling(
                        child: LeftToRight(
                          child: Text(
                            '$done/3',
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t.completeProfile,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      context.t.completeProfileText,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _FirstScan extends StatelessWidget {
  const _FirstScan();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.howScanTitle, style: context.text.titleLarge),
            IconLine(Icons.photo_camera, t.howScan1),
            IconLine(Icons.fact_check, t.howScan2),
            IconLine(Icons.photo_library, t.howScan3),
          ],
        ),
      ),
    );
  }
}

/// Counted from the scans on this phone.
class _Figures extends StatelessWidget {
  const _Figures(this.scans);

  final List<Scan> scans;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final now = DateTime.now();
    final month = scans.where(
      (s) => s.createdAt.year == now.year && s.createdAt.month == now.month,
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (final (icon, value, label) in [
            (Icons.center_focus_strong, scans.length, t.figureScans),
            (Icons.calendar_month, month.length, t.figureMonth),
            (
              Icons.grass,
              {for (final s in scans) s.cropId}.length,
              t.figureCrops,
            ),
          ])
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, color: AppColors.green, size: 22),
                      const SizedBox(height: 6),
                      CountUp(
                        value,
                        style: context.text.headlineSmall?.copyWith(
                          height: 1.3,
                        ),
                      ),
                      Text(label, style: context.text.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentScans extends StatelessWidget {
  const _RecentScans(this.scans);

  final List<Scan> scans;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Heading(
        context.t.recentScans,
        onSeeAll: () => context.go(AppTab.scans.path),
      ),
      for (final scan in scans.take(3)) ScanTile(scan),
    ],
  );
}

/// The diseases of the farmer's own crops come first.
class _Guide extends ConsumerWidget {
  const _Guide(this.mainCrops);

  final List<String> mainCrops;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).value;
    final all = [
      for (final disease in content?.diseases.values ?? const <Disease>[])
        if (disease.active) disease,
    ];
    bool own(Disease disease) => mainCrops.contains(disease.cropId);
    final diseases = [...all.where(own), ...all.where((d) => !own(d))];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(
          context.t.diseaseGuide,
          onSeeAll: () => context.go(AppTab.diseases.path),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final disease in diseases)
                  SizedBox(
                    width: 156,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () =>
                            context.push('/home/disease/${disease.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 132,
                              child: DiseasePhoto(disease.id),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    disease.name(language),
                                    style: context.text.titleMedium,
                                  ),
                                  Text(
                                    content!.cropName(disease.cropId, language),
                                    style: context.text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The crops that can be scanned, with a mark on those the farmer grows.
class _Crops extends ConsumerWidget {
  const _Crops(this.mainCrops);

  final List<String> mainCrops;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final language = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).value;
    final crops = content?.crops ?? const <Crop>[];
    final later = [
      for (final crop in crops)
        if (!crop.active) crop.name(language),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(t.supportedCrops),
        for (final crop in crops)
          if (crop.active)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 10,
                  end: 14,
                  top: 4,
                  bottom: 4,
                ),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/${crop.id}.jpg',
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(Icons.grass),
                  ),
                ),
                title: Text(
                  crop.name(language),
                  style: context.text.titleMedium,
                ),
                subtitle: Text(
                  [
                    t.diseaseCount(
                      content!.diseases.values
                          .where((d) => d.active && d.cropId == crop.id)
                          .length,
                    ),
                    if (mainCrops.contains(crop.id)) t.youGrow,
                  ].join('  •  '),
                  style: context.text.bodySmall,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    context.go('${AppTab.diseases.path}?crop=${crop.id}'),
              ),
            ),
        if (later.isNotEmpty)
          Text(
            '${t.comingSoon}: ${later.join(language == 'ur' ? '، ' : ', ')}',
            style: context.text.bodySmall,
          ),
      ],
    );
  }
}

class _PhotoTip extends StatelessWidget {
  const _PhotoTip();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Card(
      color: AppColors.forest,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/home/photo-guide'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 16,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/guide/good_1.jpg',
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      t.onboarding2Title,
                      style: context.text.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      t.photoGuide,
                      style: const TextStyle(color: AppColors.gold),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
