import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';

/// Lifts its child [pixels] and fades it in once, when it is first built.
///
/// The screen sections use `FadeSlideIn`, which moves by a fraction of the
/// child's own height. A pinned bar needs a distance that does not change with
/// what it carries, so it takes its rise in pixels from here instead.
class LiftFadeIn extends StatefulWidget {
  const LiftFadeIn({
    required this.child,
    this.pixels = 12,
    this.duration,
    super.key,
  });

  final Widget child;

  /// How far below its resting place the child starts, in logical pixels.
  final double pixels;

  final Duration? duration;

  @override
  State<LiftFadeIn> createState() => _LiftFadeInState();
}

class _LiftFadeInState extends State<LiftFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration ?? AppMotion.base,
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return widget.child;
    }
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.enter,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, widget.pixels * (1 - curved.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
