import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// An example picture of the disease, from the app itself. A disease that was added later in the
/// dashboard has no picture here and gets an icon.
class DiseasePhoto extends StatelessWidget {
  const DiseasePhoto(this.diseaseId, {super.key});

  final String diseaseId;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/diseases/$diseaseId.jpg',
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const ColoredBox(
      color: AppColors.greenLight,
      child: Center(child: Icon(Icons.eco, color: AppColors.green)),
    ),
  );
}
