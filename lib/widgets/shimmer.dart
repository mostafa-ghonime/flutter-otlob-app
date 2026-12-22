import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';

/// A single skeleton block with a light sweeping across it, used while the
/// catalog loads. Hand-drawn: no package, one controller, and it stays still
/// when motion is reduced.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    this.height = 78,
    this.width = double.infinity,
    this.radius = 16,
    super.key,
  });

  final double height;
  final double width;
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  /// The sweep only runs when motion is allowed. Started here rather than in
  /// the field so that a reduced-motion build has no ticking controller at all:
  /// a loop that cannot be turned off keeps a frame loop awake for ever, which
  /// is the thing the setting exists to prevent.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.radius);
    if (AppMotion.reduced(context)) {
      return Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: AppColors.placeholderBase,
          borderRadius: radius,
        ),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment(-1.6 + 3.2 * t, 0),
              end: Alignment(-0.6 + 3.2 * t, 0),
              colors: <Color>[
                AppColors.placeholderBase,
                AppColors.placeholderLight,
                AppColors.placeholderBase,
              ],
              stops: const <double>[0, 0.5, 1],
            ),
          ),
        );
      },
    );
  }
}
