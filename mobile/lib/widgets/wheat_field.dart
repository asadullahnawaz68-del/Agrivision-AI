import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A field of wheat that moves in the wind. The sun comes up while [morning] is true.
class WheatField extends StatefulWidget {
  const WheatField({super.key, this.morning = false});

  final bool morning;

  @override
  State<WheatField> createState() => _WheatFieldState();
}

class _WheatFieldState extends State<WheatField> with TickerProviderStateMixin {
  late final _wind = AnimationController.unbounded(vsync: this);
  late final _day = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
    value: widget.morning ? 1 : 0,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _wind.stop();
    } else if (!_wind.isAnimating) {
      const day = Duration(days: 1);
      _wind.animateTo(day.inSeconds.toDouble(), duration: day);
    }
  }

  @override
  void didUpdateWidget(WheatField old) {
    super.didUpdateWidget(old);
    if (old.morning != widget.morning) {
      widget.morning ? _day.forward() : _day.reverse();
    }
  }

  @override
  void dispose() {
    _wind.dispose();
    _day.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _FieldPainter(_wind, _day),
      ),
    ),
  );
}

class _FieldPainter extends CustomPainter {
  _FieldPainter(this.wind, this.day)
    : super(repaint: Listenable.merge([wind, day]));

  final Animation<double> wind;
  final Animation<double> day;

  static const _horizon = 0.66;
  static const _rows = 6;
  static const _night = [
    Color(0xFF08241D),
    Color(0xFF22563F),
    Color(0xFFE39A44),
  ];
  static const _morning = [
    Color(0xFF1C7A6E),
    Color(0xFF6FB596),
    Color(0xFFFFE7A0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final light = Curves.easeInOut.transform(day.value);
    final horizon = size.height * _horizon;
    final all = Offset.zero & size;
    canvas.clipRect(all);
    canvas.drawRect(
      all,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, _horizon / 2, _horizon],
          colors: [
            for (var i = 0; i < 3; i++)
              Color.lerp(_night[i], _morning[i], light)!,
          ],
        ).createShader(all),
    );
    // Darker at the top, behind the words.
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xB306231B), Color(0x0006231B)],
        ).createShader(all),
    );
    _sun(canvas, size, horizon * (1.04 - 0.55 * light));
    _hill(canvas, size, horizon - size.height * 0.05, 0.016, 0.3 + light * 0.5);
    _hill(canvas, size, horizon, 0.026, light * 0.6);
    // The same seed each time, so that every stalk stays in its place.
    final random = Random(7);
    for (var row = 0; row < _rows; row++) {
      _row(canvas, size, horizon, row / (_rows - 1), random);
    }
  }

  void _sun(Canvas canvas, Size size, double y) {
    final centre = Offset(size.width * 0.8, y);
    final radius = size.shortestSide * 0.09;
    final glow = Rect.fromCircle(center: centre, radius: radius * 6);
    canvas
      ..drawRect(
        glow,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xBFFFE28C), Color(0x00FFD678)],
          ).createShader(glow),
      )
      ..drawCircle(centre, radius, Paint()..color = const Color(0xFFFFF3C4));
  }

  void _hill(Canvas canvas, Size size, double y, double wave, double light) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 12; x += 12) {
      path.lineTo(x, y + sin(x * wave) * size.height * 0.02);
    }
    path.lineTo(size.width, size.height);
    canvas.drawPath(
      path,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF23482B),
          const Color(0xFF8DB870),
          light,
        )!,
    );
  }

  void _row(
    Canvas canvas,
    Size size,
    double horizon,
    double depth,
    Random random,
  ) {
    // Shorter stalks in a low picture, so that the sky stays free for the title.
    final scale = (0.3 + depth * 0.7) * min(1.0, size.height / 220);
    final base = horizon + (size.height - horizon) * (0.1 + depth * 1.15);
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2 * scale
      ..color = Color.lerp(
        const Color(0xFFA8A848),
        const Color(0xFF35671E),
        depth,
      )!;
    final grain = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3 * scale
      ..color = Color.lerp(
        const Color(0xFFC79A3E),
        const Color(0xFFF5C95E),
        depth,
      )!;
    final awn = Paint()
      ..strokeWidth = max(0.5, scale)
      ..color = const Color(0xFFE7C469);
    for (
      var x = -10.0;
      x < size.width + 10;
      x += (4 + 15 * scale) * (0.6 + random.nextDouble() * 0.8)
    ) {
      final length = (62 + random.nextDouble() * 18) * scale;
      final gust = sin(wind.value * 0.9 - x * 0.013) * 0.5 + 0.5;
      final bend = (3 + gust * 11 + sin(wind.value * 2 + x) * 2) * scale;
      final tip = Offset(x + bend, base - length);
      canvas.drawPath(
        Path()
          ..moveTo(x, base + 20 * scale)
          ..quadraticBezierTo(x, base - length * 0.5, tip.dx, tip.dy),
        stem,
      );
      final lean = bend / length * 1.6;
      Offset along(double up, double side) => Offset(
        tip.dx + (up * lean + side) * scale,
        tip.dy - (up - side * lean) * scale,
      );
      for (var i = 0; i < 4; i++) {
        final up = i * 5.5;
        canvas
          ..drawLine(along(up, 1.2), along(up + 4, 3.4), grain)
          ..drawLine(along(up, -1.2), along(up + 4, -3.4), grain);
      }
      canvas
        ..drawLine(along(18, 0), along(34, 3), awn)
        ..drawLine(along(18, 0), along(34, -3), awn);
    }
  }

  @override
  bool shouldRepaint(_FieldPainter old) => false;
}
