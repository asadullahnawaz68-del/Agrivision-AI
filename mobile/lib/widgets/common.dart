import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import 'app_tabs.dart';

/// A scrolling page with its buttons fixed at the bottom. Long Urdu text and large font
/// sizes scroll instead of overflowing.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.actions,
    required this.children,
    this.buttons = const [],
    this.tab,
  });

  final String? title;
  final List<Widget>? actions;
  final List<Widget> children;
  final List<Widget> buttons;

  /// Set on the main pages, which show the bar at the bottom instead of a back arrow.
  final AppTab? tab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title == null && actions == null && !Navigator.canPop(context)
          ? null
          : AppBar(
              automaticallyImplyLeading: tab == null,
              title: title == null ? null : Text(title!),
              actions: actions,
            ),
      bottomNavigationBar: tab == null ? null : AppTabs(tab!),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: children,
              ),
            ),
            if (buttons.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(spacing: 8, children: buttons),
              ),
          ],
        ),
      ),
    );
  }
}

/// Runs [onPressed] and shows a spinner meanwhile, so that it cannot be tapped twice.
class BusyButton extends StatefulWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
  });

  final String label;
  final Future<void> Function() onPressed;
  final bool outlined;

  @override
  State<BusyButton> createState() => _BusyButtonState();
}

class _BusyButtonState extends State<BusyButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = _busy
        ? const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Text(widget.label);
    final onPressed = _busy ? null : _run;
    return widget.outlined
        ? OutlinedButton(onPressed: onPressed, child: child)
        : FilledButton(onPressed: onPressed, child: child);
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFDECEA),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          spacing: 12,
          children: [
            const Icon(Icons.error, color: AppColors.danger),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

/// A round-cornered picture area with one large icon.
class IconHero extends StatelessWidget {
  const IconHero(this.icon, {super.key, this.color = AppColors.green});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppColors.greenLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Icon(icon, size: 88, color: color),
    );
  }
}

class IconLine extends StatelessWidget {
  const IconLine(this.icon, this.text, {super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 14,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.greenLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.green),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// EN | اردو
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SegmentedButton<String>(
        showSelectedIcon: false,
        style: onDark
            ? SegmentedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                selectedBackgroundColor: Colors.white,
                selectedForegroundColor: AppColors.greenDark,
              )
            : null,
        segments: const [
          ButtonSegment(value: 'en', label: Text('EN')),
          ButtonSegment(
            value: 'ur',
            label: Text(
              'اردو',
              style: TextStyle(fontFamily: 'NotoNastaliqUrdu', height: 1.4),
            ),
          ),
        ],
        selected: {Localizations.localeOf(context).languageCode},
        onSelectionChanged: (choice) =>
            ref.read(appStateProvider.notifier).setLanguage(choice.single),
      ),
    );
  }
}

/// Phone numbers, emails and codes stay left-to-right inside Urdu text.
class LeftToRight extends StatelessWidget {
  const LeftToRight({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Directionality(textDirection: TextDirection.ltr, child: child);
}

extension AppContext on BuildContext {
  AppText get t => AppText.of(this);
  TextTheme get text => Theme.of(this).textTheme;

  void showMessage(String message) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
