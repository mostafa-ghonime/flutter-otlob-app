import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/motion.dart';
import 'package:otlob_app/motion/app_motion.dart';

/// How a card arrives.
///
/// The grid does not appear, it assembles: each card fades, lifts and settles
/// from just under its own size, one after the next in reading order, so the
/// eye is taken through the row rather than shown a wall of pictures. The
/// choreography is `flutter_animate`, not a hand-rolled controller, so the
/// timing, curves and the reduced-motion path are the library's and one line
/// here changes every card in the app.
///
/// Reduced motion gets the card with no animation at all: the entrance is
/// decoration, and a person who has asked the system not to move things should
/// not be shown a staggered one.
class CardEntrance extends StatelessWidget {
  const CardEntrance({required this.index, required this.child, super.key});

  /// Position in the grid, in reading order. Drives the delay.
  final int index;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return child;
    }
    return child
        .animate(delay: OtlobMotion.staggerAt(index, max: 8))
        .fadeIn(duration: 300.ms, curve: OtlobMotion.enter)
        .slideY(
          begin: 0.06,
          end: 0,
          duration: 420.ms,
          curve: OtlobMotion.settle.curve,
        )
        .scale(
          begin: const Offset(0.965, 0.965),
          end: const Offset(1, 1),
          duration: 420.ms,
          curve: OtlobMotion.settle.curve,
        );
  }
}
