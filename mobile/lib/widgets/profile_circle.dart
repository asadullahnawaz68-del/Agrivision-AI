import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// The first letter of the name, or a person for a guest.
class ProfileCircle extends StatelessWidget {
  const ProfileCircle({super.key, this.name, this.tooltip, this.onTap});

  final String? name;
  final String? tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final letter = name?.trim().characters.firstOrNull;
    final circle = Material(
      color: AppColors.gold,
      shape: const CircleBorder(
        side: BorderSide(color: Colors.white, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 54,
          child: Center(
            child: letter == null
                ? const Icon(Icons.person, color: AppColors.ink)
                : MediaQuery.withNoTextScaling(
                    child: ExcludeSemantics(
                      child: Text(
                        letter.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
    return tooltip == null ? circle : Tooltip(message: tooltip, child: circle);
  }
}
