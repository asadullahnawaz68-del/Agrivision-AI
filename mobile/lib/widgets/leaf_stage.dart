import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

/// Where the particles are and how they look. A change is animated by [LeafStage].
@immutable
class LeafPose {
  const LeafPose({
    this.globe = 1,
    this.leaf = 1,
    this.heat = 0,
    this.affected = 0,
    this.scale = 1,
    this.x = 0,
    this.y = 0,
    this.tiltX = 0.05,
    this.tiltY = -0.35,
    this.tiltZ = -0.55,
  });

  /// 0 is a cloud of dust and 1 the globe.
  final double globe;

  /// 0 is the globe and 1 the leaf.
  final double leaf;

  /// 1 shows the heat-map colours, 0 the photo.
  final double heat;

  /// 1 lifts the diseased parts out of the leaf.
  final double affected;
  final double scale;

  /// The centre, as a share of the shorter side.
  final double x, y;
  final double tiltX, tiltY, tiltZ;

  static LeafPose lerp(LeafPose a, LeafPose b, double t) {
    double mix(double from, double to) => from + (to - from) * t;
    return LeafPose(
      globe: mix(a.globe, b.globe),
      leaf: mix(a.leaf, b.leaf),
      heat: mix(a.heat, b.heat),
      affected: mix(a.affected, b.affected),
      scale: mix(a.scale, b.scale),
      x: mix(a.x, b.x),
      y: mix(a.y, b.y),
      tiltX: mix(a.tiltX, b.tiltX),
      tiltY: mix(a.tiltY, b.tiltY),
      tiltZ: mix(a.tiltZ, b.tiltZ),
    );
  }
}

/// The 3D leaf of the website, drawn with 11,000 particles. It stands still when the phone is
/// set to show no animations.
class LeafStage extends StatefulWidget {
  const LeafStage({
    super.key,
    required this.pose,
    this.duration = const Duration(milliseconds: 1500),
    this.scanning = false,
  });

  final LeafPose pose;
  final Duration duration;

  /// Moves a light over the leaf again and again.
  final bool scanning;

  @override
  State<LeafStage> createState() => _LeafStageState();
}

class _LeafStageState extends State<LeafStage> with TickerProviderStateMixin {
  late final _clock = AnimationController.unbounded(vsync: this);
  late final _move = AnimationController(vsync: this, value: 1);
  late LeafPose _from = widget.pose;
  _Particles? _particles;

  LeafPose get _now => LeafPose.lerp(
    _from,
    widget.pose,
    Curves.easeInOutCubic.transform(_move.value),
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await rootBundle.load('assets/leaf_points.bin');
    if (mounted) setState(() => _particles = _Particles(data));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
      _move.value = 1;
    } else if (!_clock.isAnimating) {
      const day = Duration(days: 1);
      _clock.animateTo(day.inSeconds.toDouble(), duration: day);
    }
  }

  @override
  void didUpdateWidget(LeafStage old) {
    super.didUpdateWidget(old);
    if (old.pose == widget.pose) return;
    _from = LeafPose.lerp(
      _from,
      old.pose,
      Curves.easeInOutCubic.transform(_move.value),
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.value = 1;
    } else {
      _move
        ..duration = widget.duration
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _move.dispose();
    _particles?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final particles = _particles;
    return ExcludeSemantics(
      child: AnimatedOpacity(
        opacity: particles == null ? 0 : 1,
        duration: const Duration(milliseconds: 600),
        child: particles == null
            ? const SizedBox.expand()
            : RepaintBoundary(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _LeafPainter(this, particles),
                ),
              ),
      ),
    );
  }
}

class _LeafPainter extends CustomPainter {
  _LeafPainter(this.stage, this.particles)
    : super(repaint: Listenable.merge([stage._clock, stage._move]));

  final _LeafStageState stage;
  final _Particles particles;

  @override
  void paint(Canvas canvas, Size size) {
    final time = stage._clock.value;
    // One pass over the leaf takes two of every four seconds.
    final beam = stage.widget.scanning && stage._clock.isAnimating
        ? 1.3 - (time % 4) * 1.3
        : null;
    canvas.clipRect(Offset.zero & size);
    particles.paint(canvas, size, stage._now, time, beam);
  }

  @override
  bool shouldRepaint(_LeafPainter old) => old.particles != particles;
}

/// Reads assets/leaf_points.bin and places every particle. The layout of the file and the
/// shapes are those of dashboard/lib/leaf-stage.ts.
class _Particles {
  _Particles(ByteData data) : count = data.lengthInBytes ~/ _bytes {
    final random = Random(7);
    for (var i = 0; i < count; i++) {
      final at = i * _bytes;
      double place(int n) => data.getInt16(at + n * 2, Endian.little) / 32767;
      int byte(int n) => data.getUint8(at + 8 + n);
      final u = place(0), v = place(1);
      final longitude = place(2) * pi, latitude = place(3) * pi / 2;
      final light = (u < 0 ? 1.16 : 0.74) + 0.1 * sin(u * 190);
      int shade(int value) => (value * light).round().clamp(0, 255);
      final r1 = random.nextDouble(), r2 = random.nextDouble();
      final radius = 0.35 + 2.6 * sqrt(r1);
      _dust.addAll([radius, r2 * 2 * pi, (random.nextDouble() - 0.5) * 1.5]);
      _delay.addAll([r1 * 0.55, r2 * 0.55]);
      _leaf.addAll([u, v]);
      _globe.addAll([cos(latitude), sin(latitude), longitude]);
      _photo.add(_rgb(shade(byte(0)), shade(byte(1)), shade(byte(2))));
      _heat.add(_rgb(shade(byte(3)), shade(byte(4)), shade(byte(5))));
      _diseased.add(byte(6) > 127);
      _land.add(_landColour(byte(7) / 255));
    }
  }

  static const _bytes = 16;
  static const _dotSize = 16.0;

  final int count;
  final _dust = <double>[], _delay = <double>[];
  final _leaf = <double>[], _globe = <double>[];
  final _photo = <int>[], _heat = <int>[], _land = <int>[];
  final _diseased = <bool>[];

  late final _transforms = Float32List(count * 4);
  late final _colors = Int32List(count);
  late final _rects = Float32List.fromList([
    for (var i = 0; i < count; i++) ...[0, 0, _dotSize, _dotSize],
  ]);
  late final ui.Image _dot = _drawDot();

  static int _rgb(int r, int g, int b) => r << 16 | g << 8 | b;

  static int _mix(int a, int b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    int part(int shift) {
      final from = a >> shift & 255;
      return (from + ((b >> shift & 255) - from) * t).round() << shift;
    }

    return part(16) | part(8) | part(0);
  }

  static int _landColour(double cases) => cases < 0.45
      ? _mix(0x33805A, 0x8CAD4D, (cases - 0.08) / 0.37)
      : _mix(0x8CAD4D, 0xFFC247, (cases - 0.45) / 0.4);

  static double _step(double from, double value) {
    final t = ((value - from) / 0.45).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  static ui.Image _drawDot() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawCircle(
      const Offset(_dotSize / 2, _dotSize / 2),
      _dotSize / 2 - 1,
      Paint()..color = Colors.white,
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(_dotSize.toInt(), _dotSize.toInt());
    picture.dispose();
    return image;
  }

  void dispose() => _dot.dispose();

  void paint(
    Canvas canvas,
    Size size,
    LeafPose pose,
    double time,
    double? beam,
  ) {
    final unit = size.shortestSide * 0.5;
    final centreX = size.width / 2 + pose.x * size.shortestSide;
    final centreY = size.height / 2 + pose.y * size.shortestSide;
    final sinX = sin(pose.tiltX), cosX = cos(pose.tiltX);
    final sinY = sin(pose.tiltY + sin(time * 0.5) * 0.12 * pose.leaf);
    final cosY = cos(pose.tiltY + sin(time * 0.5) * 0.12 * pose.leaf);
    final sinZ = sin(pose.tiltZ), cosZ = cos(pose.tiltZ);

    for (var i = 0; i < count; i++) {
      final toGlobe = _step(_delay[i * 2], pose.globe);
      final toLeaf = _step(_delay[i * 2 + 1], pose.leaf);
      final u = _leaf[i * 2], v = _leaf[i * 2 + 1];
      final diseased = _diseased[i];
      var x = 0.0, y = 0.0, z = 0.0;
      if (toGlobe < 1) {
        final radius = _dust[i * 3];
        final angle = _dust[i * 3 + 1] + time * (0.32 - 0.07 * radius);
        x = cos(angle) * radius;
        y = _dust[i * 3 + 2];
        z = sin(angle) * radius;
      }
      if (toLeaf < 1 && toGlobe > 0) {
        final longitude = _globe[i * 3 + 2] - time * 0.35 + 1.2;
        final flat = _globe[i * 3];
        x += (flat * sin(longitude) - x) * toGlobe;
        y += (_globe[i * 3 + 1] - y) * toGlobe;
        z += (flat * cos(longitude) - z) * toGlobe;
      }
      var glow = 0.0;
      if (toLeaf > 0) {
        final wave = sin(v * 7 + time * 0.9) * u.abs() * 0.16;
        final leafZ = 0.12 - u.abs() * 0.62 - v * v * 0.42 + wave;
        x += (u * 1.35 + sin(v * 1.7) * 0.07 - x) * toLeaf;
        y += (v - y) * toLeaf;
        z += (leafZ - z) * toLeaf;
        // On the way from the globe to the leaf the particles fly apart.
        final apart = sin(pi * toLeaf);
        if (apart > 0.01) {
          x += apart * sin(_dust[i * 3 + 1] * 3) * 0.35;
          y += apart * cos(_dust[i * 3] * 9) * 0.3;
          z += apart * 0.3;
        }
        if (diseased) z += pose.affected * 0.12;
        if (beam != null) {
          final distance = (v - beam) * 10;
          if (distance.abs() < 3) glow = exp(-distance * distance) * toLeaf;
          z += glow * 0.13;
        }
      }

      var color = _mix(i % 5 < 2 ? 0xFFC75C : 0x5C9E61, _land[i], toGlobe);
      if (toLeaf > 0) {
        final heat = ((v - 1.09 + pose.heat * 2.3) / 0.12).clamp(0.0, 1.0);
        var leafColor = _mix(_photo[i], _heat[i], heat);
        leafColor = _mix(
          leafColor,
          diseased ? 0xFF9424 : 0x295433,
          pose.affected,
        );
        color = _mix(_mix(color, leafColor, toLeaf), 0xFFE9A8, glow * 0.7);
      }

      final x1 = x * cosZ - y * sinZ, y1 = x * sinZ + y * cosZ;
      final x2 = x1 * cosY - z * sinY, z2 = x1 * sinY + z * cosY;
      final y3 = y1 * cosX - z2 * sinX, z3 = y1 * sinX + z2 * cosX;
      final depth = 4 / (4 - z3 * pose.scale);
      // The far side of the globe is hidden, or it would shine through.
      final behind = toGlobe * (1 - toLeaf);
      final shown = z3 < 0 && depth > 0 ? 1 - behind * min(1, -z3 * 4) : 1.0;
      final width = 0.012 + 0.007 * toGlobe + 0.018 * toLeaf;
      final dot = unit * width * pose.scale * depth / _dotSize;
      final half = dot * _dotSize / 2;
      _transforms[i * 4] = depth <= 0 ? 0 : dot;
      _transforms[i * 4 + 1] = 0;
      _transforms[i * 4 + 2] = centreX + x2 * unit * pose.scale * depth - half;
      _transforms[i * 4 + 3] = centreY - y3 * unit * pose.scale * depth - half;
      final faded = diseased || toLeaf < 1 ? 1.0 : 1 - pose.affected * 0.5;
      _colors[i] = (shown * faded * 255).round() << 24 | color;
    }
    canvas.drawRawAtlas(
      _dot,
      _transforms,
      _rects,
      _colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }
}
