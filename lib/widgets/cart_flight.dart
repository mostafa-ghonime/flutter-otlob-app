import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';

/// The thing you added, going where it went.
///
/// A cart that only changes a number asks the reader to trust that the tap
/// landed somewhere. So the tap throws something: a small coral disc leaves the
/// button, arcs over the page and lands on the cart in the bar, and the bar's
/// badge takes the count. It is the same object in both places, which is what
/// makes the two screens feel like one app rather than two pages.
///
/// It runs on the overlay, so it is never clipped by a list or a sheet, and it
/// removes itself when it lands. Under reduced motion it does not run at all:
/// the count in the bar is the answer, and a flying dot would be noise.
class CartFlight {
  const CartFlight._();

  static const Duration _duration = Duration(milliseconds: 620);

  /// Where the cart sits in the bar, in the coordinates of [context]'s screen.
  static Offset cartTarget(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double width = screen.width - AppBottomNav.inset * 2;
    final double item = width / 5;
    // The cart is the third of five.
    final double x = AppBottomNav.inset + item * 2.5;
    final double y =
        screen.height - AppBottomNav.air - AppBottomNav.height * 0.55;
    return Offset(x, y);
  }

  /// Throws a disc from [from] to the cart. [onArrive] runs when it lands.
  static Future<void> launch(
    BuildContext context, {
    required Offset from,
    VoidCallback? onArrive,
  }) async {
    if (AppMotion.reduced(context)) {
      onArrive?.call();
      return;
    }
    final OverlayState overlay = Overlay.of(context);
    final Offset to = cartTarget(context);
    final double travel = (to - from).distance;
    final double arc = math.min(160, 60 + travel * 0.28);

    late OverlayEntry entry;
    final Completer<void> done = Completer<void>();
    entry = OverlayEntry(
      builder: (BuildContext context) {
        return _Flight(from: from, to: to, arc: arc, duration: _duration);
      },
    );
    overlay.insert(entry);
    await Future<void>.delayed(_duration);
    entry.remove();
    onArrive?.call();
    if (!done.isCompleted) {
      done.complete();
    }
    return done.future;
  }
}

class _Flight extends StatefulWidget {
  const _Flight({
    required this.from,
    required this.to,
    required this.arc,
    required this.duration,
  });

  final Offset from;
  final Offset to;
  final double arc;
  final Duration duration;

  @override
  State<_Flight> createState() => _FlightState();
}

class _FlightState extends State<_Flight> with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _run,
        builder: (BuildContext context, Widget? child) {
          final double t = Curves.easeInOutCubic.transform(_run.value);
          // A quadratic arc: the disc rises before it falls onto the bar, which
          // is what makes it read as thrown rather than dragged.
          final Offset mid = Offset(
            (widget.from.dx + widget.to.dx) / 2,
            math.min(widget.from.dy, widget.to.dy) - widget.arc,
          );
          final double w0 = (1 - t) * (1 - t);
          final double w1 = 2 * (1 - t) * t;
          final double w2 = t * t;
          final Offset at = Offset(
            w0 * widget.from.dx + w1 * mid.dx + w2 * widget.to.dx,
            w0 * widget.from.dy + w1 * mid.dy + w2 * widget.to.dy,
          );
          final double scale = 1 - 0.55 * t;
          final double fade = t < 0.85 ? 1.0 : 1 - (t - 0.85) / 0.15;

          return Stack(
            children: <Widget>[
              Positioned(
                left: at.dx - 15,
                top: at.dy - 15,
                child: Opacity(
                  opacity: fade.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
