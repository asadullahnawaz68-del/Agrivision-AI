import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// A picture at the top and a white sheet over it, with the buttons fixed at the bottom. The
/// sheet scrolls, so long Urdu text and large font sizes fit.
class SheetPage extends StatelessWidget {
  const SheetPage({
    super.key,
    required this.picture,
    this.pictureShare = 0.4,
    this.header = const SizedBox.shrink(),
    required this.sheet,
    this.buttons = const [],
  });

  final Widget picture;

  /// How much of the height the picture gets. It is lower while the keyboard is open.
  final double pictureShare;

  /// Shown over the picture.
  final Widget header;
  final Widget sheet;
  final List<Widget> buttons;

  static const _corner = 28.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final typing = media.viewInsets.bottom > 0;
    // Small phones and large font sizes need the space for the words.
    final crowded = media.size.height < 640 || media.textScaler.scale(10) > 13;
    final height = typing
        ? media.padding.top + 76
        : media.size.height * pictureShare * (crowded ? 0.55 : 1);
    return Scaffold(
      backgroundColor: AppColors.night,
      body: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                // Goes on behind the round corners of the sheet.
                Positioned.fill(bottom: -_corner, child: picture),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: header,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(_corner),
                ),
              ),
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (_, space) => Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(_corner),
                          ),
                          child: sheet,
                        ),
                      ),
                      if (buttons.isNotEmpty)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: space.maxHeight * 0.7,
                          ),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                            child: Column(spacing: 8, children: buttons),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The dark green light behind the 3D leaf.
class NightBackground extends StatelessWidget {
  const NightBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        radius: 0.9,
        colors: [AppColors.forest, Color(0xFF0C2A1A), AppColors.night],
        stops: [0, 0.6, 1],
      ),
    ),
    child: child,
  );
}
