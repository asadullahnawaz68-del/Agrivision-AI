import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/crop_tiles.dart';
import '../../widgets/leaf_stage.dart';
import '../../widgets/sheet_page.dart';
import 'intro_film.dart';

/// PID3 to PID5 (OH-01). Also opened from Settings, to read it again.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [_WhatItDoes(), _GoodPhoto(), _Limits()];

  /// The leaf for each page: with the heat-map, as a photo and with the affected area.
  static const _poses = [
    LeafPose(heat: 1, scale: 0.92, y: 0.05),
    LeafPose(scale: 0.92, y: 0.05, tiltY: 0.3, tiltZ: -0.3),
    LeafPose(affected: 1, scale: 0.92, y: 0.05, tiltY: -0.6, tiltZ: -0.2),
  ];

  final _controller = PageController();
  int _page = 0;
  bool _filmOver = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _filmOver = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _last => _page == _pages.length - 1;

  void _next() => _last
      ? widget.onDone()
      : _controller.nextPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 600),
    child: _filmOver
        ? _guide(context)
        : IntroFilm(onDone: () => setState(() => _filmOver = true)),
  );

  Widget _guide(BuildContext context) => SheetPage(
    pictureShare: 0.36,
    picture: NightBackground(
      child: LeafStage(pose: _poses[_page], scanning: _page == 1),
    ),
    header: Align(
      alignment: AlignmentDirectional.topEnd,
      child: SizedBox(
        width: 120,
        child: TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white)
              .merge(Theme.of(context).textButtonTheme.style),
          onPressed: widget.onDone,
          child: Text(context.t.skip),
        ),
      ),
    ),
    sheet: PageView(
      controller: _controller,
      onPageChanged: (page) => setState(() => _page = page),
      children: _pages,
    ),
    buttons: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          for (var i = 0; i < _pages.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: i == _page ? 28 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == _page ? AppColors.green : Colors.black26,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
      const SizedBox(height: 4),
      FilledButton(
        onPressed: _next,
        child: Text(_last ? context.t.getStarted : context.t.next),
      ),
    ],
  );
}

class _WhatItDoes extends StatelessWidget {
  const _WhatItDoes();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
    children: [
      Text(context.t.onboarding1Title, style: context.text.headlineSmall),
      const SizedBox(height: 12),
      IconLine(Icons.coronavirus, context.t.onboarding1Detect),
      IconLine(Icons.speed, context.t.onboarding1Severity),
      IconLine(Icons.medical_services, context.t.onboarding1Advice),
    ],
  );
}

class _GoodPhoto extends StatelessWidget {
  const _GoodPhoto();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
    children: [
      Row(
        spacing: 12,
        children: [
          _Example('photo_good', context.t.goodPhoto, good: true),
          _Example('photo_bad', context.t.badPhoto, good: false),
        ],
      ),
      const SizedBox(height: 20),
      Text(context.t.onboarding2Title, style: context.text.headlineSmall),
      const SizedBox(height: 12),
      IconLine(Icons.eco, context.t.tipOneLeaf),
      IconLine(Icons.wb_sunny, context.t.tipDaylight),
      IconLine(Icons.crop_free, context.t.tipFillFrame),
      IconLine(Icons.wallpaper, context.t.tipBackground),
    ],
  );
}

class _Example extends StatelessWidget {
  const _Example(this.asset, this.label, {required this.good});

  final String asset;
  final String label;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final color = good ? AppColors.green : AppColors.danger;
    return Expanded(
      child: Column(
        spacing: 8,
        children: [
          Container(
            height: 130,
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 3),
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: AssetImage('assets/images/$asset.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            alignment: AlignmentDirectional.topEnd,
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: color,
              child: Icon(
                good ? Icons.check : Icons.close,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          Text(label, style: context.text.titleMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _Limits extends StatelessWidget {
  const _Limits();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
    children: [
      Text(context.t.onboarding3Title, style: context.text.headlineSmall),
      const SizedBox(height: 12),
      Text(context.t.onboarding3Text),
      const SizedBox(height: 20),
      Text(context.t.cropsNow, style: context.text.titleMedium),
      const SizedBox(height: 12),
      const CropTiles(),
    ],
  );
}
