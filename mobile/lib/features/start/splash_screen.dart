import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';
import '../../widgets/sheet_page.dart';

/// PID1. Shown while the saved settings are read.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              TweenAnimationBuilder(
                tween: Tween(begin: 0.7, end: 1.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: const Logo(size: 120, color: Colors.white),
              ),
              Text(
                context.t.appName,
                style: context.text.headlineSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
              Text(
                context.t.tagline,
                style: context.text.bodyLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 32),
              const SizedBox(
                width: 140,
                child: LinearProgressIndicator(
                  color: AppColors.gold,
                  backgroundColor: Colors.white24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
