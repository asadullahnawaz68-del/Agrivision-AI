import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';

/// PID1. Shown while the saved settings are read.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.greenDark,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const Logo(size: 120, color: Colors.white),
            Text(
              context.t.appName,
              style: context.text.headlineSmall?.copyWith(color: Colors.white),
            ),
            Text(
              context.t.tagline,
              style: context.text.bodyLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: AppColors.gold),
          ],
        ),
      ),
    );
  }
}
