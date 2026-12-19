import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';

/// Shrinks its child a little while it is held, so every tappable surface
/// answers the finger.
///
/// The press is tracked with a [Listener], not a gesture recogniser, so this
/// wraps a card, a button or an [InkWell] without taking the tap away from it.
/// Nothing moves when the platform asks for reduced motion.
class PressScale extends StatefulWidget {
  const PressScale({
    required this.child,
    this.onTap,
    this.scale = 0.97,
    super.key,
  });

  final Widget child;

  /// When set, the wrapper handles the tap itself. When null, the child keeps
  /// its own tap handling and this only provides the press animation.
  final VoidCallback? onTap;

  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _held = false;

  void _setHeld(bool value) {
    if (value != _held && mounted) {
      setState(() => _held = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget animated = Listener(
      onPointerDown: (_) => _setHeld(true),
      onPointerUp: (_) => _setHeld(false),
      onPointerCancel: (_) => _setHeld(false),
      child: AnimatedScale(
        scale: _held && !AppMotion.reduced(context) ? widget.scale : 1,
        duration: AppMotion.of(context, AppMotion.fast),
        curve: AppMotion.press,
        child: widget.child,
      ),
    );

    if (widget.onTap == null) {
      return animated;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: animated,
    );
  }
}
