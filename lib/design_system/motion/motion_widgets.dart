import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';

import 'package:otlob_app/design_system/tokens/motion.dart';

/// The named motions, as widgets, so a screen asks for a motion by name
/// instead of inventing a curve.
///
/// Each one is grounded in a studied app and keeps that app's timing: the
/// stagger step and the rise are Airbnb's card grid, the roll is Linear's
/// counters, the pop is the Shop badge. All three collapse to the end state
/// when the platform asks for reduced motion.

/// Fades and lifts its child into place, [index] steps behind the one before.
class StaggerRise extends StatefulWidget {
  const StaggerRise({
    required this.index,
    required this.child,
    this.rise = 14,
    super.key,
  });

  final int index;
  final Widget child;

  /// How far the child travels, in logical pixels.
  final double rise;

  @override
  State<StaggerRise> createState() => _StaggerRiseState();
}

class _StaggerRiseState extends State<StaggerRise>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: OtlobMotion.base,
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(OtlobMotion.staggerAt(widget.index), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: OtlobMotion.enter,
    );
    if (OtlobMotion.reduced(context)) {
      return widget.child;
    }
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, widget.rise / 100),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}

/// A number that rolls to its new value instead of snapping.
class NumberRoll extends StatelessWidget {
  const NumberRoll({
    required this.value,
    this.style,
    this.suffix = '',
    super.key,
  });

  final num value;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final duration = OtlobMotion.of(context, OtlobMotion.fast);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: OtlobMotion.enter,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.35),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Text(
        '${value.toStringAsFixed(0)}$suffix',
        key: ValueKey<num>(value),
        style: style,
      ),
    );
  }
}

/// A badge that pops when its count changes, and stays still when it does not.
class BadgePop extends StatefulWidget {
  const BadgePop({required this.count, super.key});

  final int count;

  @override
  State<BadgePop> createState() => _BadgePopState();
}

class _BadgePopState extends State<BadgePop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: OtlobMotion.fast,
    value: 1,
  );

  @override
  void didUpdateWidget(BadgePop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count && !OtlobMotion.reduced(context)) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: CurvedAnimation(parent: _controller, curve: OtlobMotion.press),
      child: Text(
        '${widget.count}',
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: OtlobColors.ink,
        ),
      ),
    );
  }
}
