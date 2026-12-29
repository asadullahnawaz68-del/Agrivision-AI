import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';

/// PID19 (OH-03): four good and four bad photos. They are part of the app, so it works
/// offline. Opened from the camera and from Settings.
class PhotoGuideScreen extends StatelessWidget {
  const PhotoGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppPage(
      title: t.photoGuide,
      buttons: [
        FilledButton(onPressed: () => context.pop(), child: Text(t.gotIt)),
      ],
      children: [
        Text(t.guideGood, style: context.text.titleLarge),
        const SizedBox(height: 8),
        _Examples(
          good: true,
          labels: [
            t.tipOneLeaf,
            t.tipDaylight,
            t.tipBackground,
            t.tipFillFrame,
          ],
        ),
        const SizedBox(height: 20),
        Text(t.guideBad, style: context.text.titleLarge),
        const SizedBox(height: 8),
        _Examples(
          good: false,
          labels: [t.guideBlurry, t.guideDark, t.guideBright, t.guideMany],
        ),
      ],
    );
  }
}

class _Examples extends StatelessWidget {
  const _Examples({required this.good, required this.labels});

  final bool good;
  final List<String> labels;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      for (var i = 0; i < labels.length; i += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [for (var j = i; j < i + 2; j++) _example(context, j)],
        ),
    ],
  );

  Widget _example(BuildContext context, int i) {
    final color = good ? AppColors.green : AppColors.danger;
    return Expanded(
      child: Column(
        spacing: 6,
        children: [
          Stack(
            children: [
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border.all(color: color, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/guide/${good ? 'good' : 'bad'}_${i + 1}.jpg',
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              PositionedDirectional(
                top: 8,
                end: 8,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: color,
                  child: Icon(
                    good ? Icons.check : Icons.close,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          Text(labels[i], textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
