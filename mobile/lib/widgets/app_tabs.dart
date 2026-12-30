import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'common.dart';

enum AppTab {
  home('/home'),
  diseases('/home/diseases'),
  scans('/home/scans'),
  settings('/home/settings');

  const AppTab(this.path);
  final String path;
}

/// The bar at the bottom of the four main pages, with the camera in the middle.
class AppTabs extends StatelessWidget {
  const AppTabs(this.selected, {super.key});

  final AppTab selected;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget tab(AppTab tab, IconData icon, IconData filled, String label) =>
        Expanded(
          child: _TabButton(
            icon: tab == selected ? filled : icon,
            label: label,
            selected: tab == selected,
            onTap: tab == selected ? null : () => context.go(tab.path),
          ),
        );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFDDE5DA))),
      ),
      child: SafeArea(
        top: false,
        // The labels are short and the icons say the same, so they stay near normal size.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                tab(AppTab.home, Icons.home_outlined, Icons.home, t.home),
                tab(
                  AppTab.diseases,
                  Icons.menu_book_outlined,
                  Icons.menu_book,
                  t.diseasesTab,
                ),
                Expanded(
                  child: Center(
                    child: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.ink,
                        fixedSize: const Size.square(56),
                      ),
                      iconSize: 28,
                      tooltip: t.scanTab,
                      onPressed: () => context.push('/home/scan'),
                      icon: const Icon(Icons.photo_camera),
                    ),
                  ),
                ),
                tab(
                  AppTab.scans,
                  Icons.photo_library_outlined,
                  Icons.photo_library,
                  t.myScans,
                ),
                tab(
                  AppTab.settings,
                  Icons.settings_outlined,
                  Icons.settings,
                  t.settings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.greenDark : AppColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                color: selected ? AppColors.greenLight : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
