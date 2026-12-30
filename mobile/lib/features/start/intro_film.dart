import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/leaf_stage.dart';
import '../../widgets/sheet_page.dart';

/// The opening film: dust becomes the globe, the globe becomes a leaf, and the disease is found.
class IntroFilm extends StatefulWidget {
  const IntroFilm({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroFilm> createState() => _IntroFilmState();
}

class _IntroFilmState extends State<IntroFilm> {
  static const _scenes = [
    LeafPose(globe: 0, leaf: 0, scale: 0.8, tiltX: 0.35, tiltY: 0, tiltZ: 0),
    LeafPose(leaf: 0, scale: 0.86, tiltX: 0.3, tiltY: 0.15, tiltZ: 0),
    LeafPose(scale: 1.15, y: -0.06),
    LeafPose(scale: 1.15, y: -0.06, heat: 1),
  ];
  static const _sceneTime = Duration(milliseconds: 2600);

  late final Timer _timer;
  int _scene = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_sceneTime, (_) {
      if (_scene == _scenes.length - 1) return widget.onDone();
      setState(() => _scene++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final captions = [t.introCrops, t.introWorld, t.introLeaf, t.introFound];
    return Scaffold(
      backgroundColor: AppColors.night,
      body: NightBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            LeafStage(
              pose: _scenes[_scene],
              duration: const Duration(milliseconds: 2000),
              scanning: _scene == _scenes.length - 1,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: SizedBox(
                        width: 110,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ).merge(Theme.of(context).textButtonTheme.style),
                          onPressed: widget.onDone,
                          child: Text(t.skip),
                        ),
                      ),
                    ),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 700),
                      // The old words are gone before the new ones come.
                      switchInCurve: const Interval(
                        0.5,
                        1,
                        curve: Curves.easeOutCubic,
                      ),
                      switchOutCurve: const Interval(0.5, 1),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        captions[_scene],
                        key: ValueKey(_scene),
                        textAlign: TextAlign.center,
                        style: context.text.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontSize: 32,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    TweenAnimationBuilder(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: _sceneTime * _scenes.length,
                      builder: (_, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 3,
                        color: AppColors.gold,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
