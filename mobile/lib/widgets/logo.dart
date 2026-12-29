import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// The leaf inside a scan frame.
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 64, this.color = AppColors.green});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.crop_free, size: size, color: color),
        Icon(Icons.eco, size: size * 0.5, color: color),
      ],
    ),
  );
}
