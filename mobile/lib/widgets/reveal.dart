import 'package:material_ui/material_ui.dart';

/// Its child comes in from below, one after the other by [order]. Nothing moves when the
/// person has turned animations off on the phone.
class Reveal extends StatefulWidget {
  const Reveal({super.key, this.order = 0, required this.child});

  final int order;
  final Widget child;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const _step = 90;
  static const _length = 520;

  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _length + _step * widget.order),
  );
  late final _shown = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _step * widget.order / (_length + _step * widget.order),
      1,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _shown,
    child: AnimatedBuilder(
      animation: _shown,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, 28 * (1 - _shown.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

/// Counts up to [value] when it is first shown.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.toDouble()),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (_, shown, _) => Text('${shown.round()}', style: style),
  );
}
