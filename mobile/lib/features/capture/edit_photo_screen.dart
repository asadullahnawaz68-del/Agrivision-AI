import 'dart:math';
import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/common.dart';
import 'edit_photo.dart';

/// PID21 (IC-06). Returns the edited photo, or nothing when the user goes back.
class EditPhotoScreen extends StatefulWidget {
  const EditPhotoScreen({super.key, required this.photo});

  final Uint8List photo;

  @override
  State<EditPhotoScreen> createState() => _EditPhotoScreenState();
}

class _EditPhotoScreenState extends State<EditPhotoScreen> {
  static const _whole = Rect.fromLTWH(0, 0, 1, 1);

  /// In pixels, before turning. Null until the photo is decoded.
  Size? _pixels;
  int _turns = 0;
  Rect _area = _whole;

  @override
  void initState() {
    super.initState();
    decodeImageFromList(widget.photo).then((image) {
      final size = Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      if (mounted) setState(() => _pixels = size);
    });
  }

  Size get _turned => _turns.isEven ? _pixels! : _pixels!.flipped;

  void _turn(int step) => setState(() {
    _turns += step;
    _area = _whole;
  });

  Future<void> _done() async {
    final unchanged = _turns % 4 == 0 && _area == _whole;
    final photo = unchanged
        ? widget.photo
        : await editPhoto(widget.photo, turns: _turns, area: _area);
    if (mounted) context.pop(photo);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.cropAndRotate)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 12,
            children: [
              Text(t.cropHelp, textAlign: TextAlign.center),
              Expanded(
                child: _pixels == null
                    ? const Center(child: CircularProgressIndicator())
                    : Center(
                        child: AspectRatio(
                          aspectRatio: _turned.aspectRatio,
                          child: _CropArea(
                            area: _area,
                            smallest: smallestCrop(_turned),
                            onChanged: (area) => setState(() => _area = area),
                            child: RotatedBox(
                              quarterTurns: _turns,
                              child: Image.memory(
                                widget.photo,
                                fit: BoxFit.fill,
                                gaplessPlayback: true,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              // The directions are those of the photo, so they do not change in Urdu.
              LeftToRight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _tool(Icons.rotate_left, t.rotateLeft, () => _turn(-1)),
                    _tool(Icons.rotate_right, t.rotateRight, () => _turn(1)),
                    _tool(
                      Icons.restart_alt,
                      t.reset,
                      () => setState(() {
                        _turns = 0;
                        _area = _whole;
                      }),
                    ),
                  ],
                ),
              ),
              BusyButton(label: t.done, onPressed: _done),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tool(IconData icon, String label, VoidCallback onPressed) =>
      IconButton.filledTonal(
        icon: Icon(icon),
        iconSize: 28,
        tooltip: label,
        onPressed: onPressed,
      );
}

/// The frame with four corners to drag. It can also be moved as a whole.
class _CropArea extends StatelessWidget {
  const _CropArea({
    required this.area,
    required this.smallest,
    required this.onChanged,
    required this.child,
  });

  static const _handle = 48.0;

  final Rect area;
  final Size smallest;
  final ValueChanged<Rect> onChanged;
  final Widget child;

  void _move(Offset by) => onChanged(
    area.shift(
      Offset(
        by.dx.clamp(-area.left, 1 - area.right),
        by.dy.clamp(-area.top, 1 - area.bottom),
      ),
    ),
  );

  void _drag(Offset by, {required bool left, required bool top}) {
    var Rect(left: l, top: t, right: r, bottom: b) = area;
    if (left) {
      l = (l + by.dx).clamp(0, max(0, r - smallest.width));
    } else {
      r = (r + by.dx).clamp(min(1, l + smallest.width), 1);
    }
    if (top) {
      t = (t + by.dy).clamp(0, max(0, b - smallest.height));
    } else {
      b = (b + by.dy).clamp(min(1, t + smallest.height), 1);
    }
    onChanged(Rect.fromLTRB(l, t, r, b));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      final frame = Rect.fromLTRB(
        area.left * size.width,
        area.top * size.height,
        area.right * size.width,
        area.bottom * size.height,
      );
      Offset share(Offset delta) =>
          Offset(delta.dx / size.width, delta.dy / size.height);
      return Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          child,
          CustomPaint(painter: _FramePainter(frame)),
          Positioned.fromRect(
            rect: frame,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (drag) => _move(share(drag.delta)),
            ),
          ),
          for (final left in [true, false])
            for (final top in [true, false])
              Positioned(
                key: ValueKey(
                  'corner-${top ? 'top' : 'bottom'}-${left ? 'left' : 'right'}',
                ),
                left: (left ? frame.left : frame.right) - _handle / 2,
                top: (top ? frame.top : frame.bottom) - _handle / 2,
                width: _handle,
                height: _handle,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (drag) =>
                      _drag(share(drag.delta), left: left, top: top),
                  child: const Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(blurRadius: 4)],
                      ),
                      child: SizedBox.square(dimension: 22),
                    ),
                  ),
                ),
              ),
        ],
      );
    },
  );
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.frame);

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRect(frame),
      Paint()..color = Colors.black54,
    );
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRect(frame, line);
    line.strokeWidth = 1;
    for (final part in [1 / 3, 2 / 3]) {
      final x = frame.left + frame.width * part;
      final y = frame.top + frame.height * part;
      canvas
        ..drawLine(Offset(x, frame.top), Offset(x, frame.bottom), line)
        ..drawLine(Offset(frame.left, y), Offset(frame.right, y), line);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.frame != frame;
}
