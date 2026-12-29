import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_state.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';

class AgriVisionApp extends ConsumerStatefulWidget {
  const AgriVisionApp({super.key});

  @override
  ConsumerState<AgriVisionApp> createState() => _AgriVisionAppState();
}

class _AgriVisionAppState extends ConsumerState<AgriVisionApp> {
  @override
  void initState() {
    super.initState();
    ref
        .read(appStateProvider.future)
        .then((_) => ref.read(appStateProvider.notifier).refreshProfile());
  }

  @override
  Widget build(BuildContext context) {
    final locale = Locale(ref.watch(appStateProvider).value?.language ?? 'ur');
    return MaterialApp.router(
      onGenerateTitle: (context) => AppText.of(context).appName,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: appTheme(locale),
      // Flutter turns the layout right-to-left when the language is Urdu.
      locale: locale,
      supportedLocales: AppText.supportedLocales,
      localizationsDelegates: const [
        AppText.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
