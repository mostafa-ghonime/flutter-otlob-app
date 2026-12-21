import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// The motion system: the only place in the app where a duration, a curve or a
/// spring is decided.
///
/// A screen asks for a *role* (a page arriving, a card entering, a tap
/// answering back) and gets the timing that role owns. Nothing outside this
/// file invents a millisecond value or a bare curve, so changing how the app
/// moves is one edit here and every screen follows.
///
/// The roles are grounded in how the studied apps move:
///
/// * **Press** answers within a frame or two, on an overshooting curve, so the
///   surface feels physical under the finger.
/// * **Enter** is short and decelerating: fast at the start, settled at the
///   end, because the eye reads the arrival, not the travel.
/// * **Exit** is shorter still and accelerating: leaving is never slower than
///   arriving.
/// * **Emphasised** is the one long move, for a screen change or a shared
///   element travelling between two screens.
/// * **Spring** is for anything that should read as weight: a cart bar
///   landing, a quantity stepping, a sheet settling. It overshoots once and
///   stops, never bounces twice.
abstract final class OtlobMotion {
  // ---------------------------------------------------------------------------
  // Durations, named by role.
  // ---------------------------------------------------------------------------

  /// A colour or an icon swapping. Below the threshold of noticing.
  static const Duration instant = Duration(milliseconds: 90);

  /// A tap answering back, a badge popping, a chip selecting.
  static const Duration fast = Duration(milliseconds: 130);

  /// A list item arriving, a state changing, a field focusing.
  static const Duration base = Duration(milliseconds: 240);

  /// A page arriving, a cover collapsing.
  static const Duration slow = Duration(milliseconds: 360);

  /// A shared element travelling between two screens, and the screen change
  /// that carries it.
  static const Duration page = Duration(milliseconds: 460);

  /// The gap between two items of a staggered list. Small enough that ten
  /// items still finish inside one [slow].
  static const Duration stagger = Duration(milliseconds: 45);

  /// How long the first-load skeleton holds before the content replaces it.
  static const Duration skeleton = Duration(milliseconds: 900);

  // ---------------------------------------------------------------------------
  // Curves, named by what they are for.
  // ---------------------------------------------------------------------------

  /// A surface answering a press: overshoots a little, so it reads as weight.
  static const Curve press = Cubic(0.34, 1.56, 0.64, 1);

  /// Something arriving: fast out of the gate, long and quiet at the end.
  static const Curve enter = Cubic(0.16, 1, 0.3, 1);

  /// Something leaving: the mirror of [enter], and shorter.
  static const Curve exit = Cubic(0.7, 0, 0.84, 0);

  /// The long, deliberate move: a screen change, a shared element in flight.
  /// No bounce, no drag at either end.
  static const Curve emphasised = Cubic(0.2, 0, 0, 1);

  /// A value that keeps moving while it is read: a counter, a progress ring.
  static const Curve linear = Curves.linear;

  /// Decorative loops: a shimmer sweeping, a loader breathing.
  static const Curve loop = Curves.easeInOut;

  // ---------------------------------------------------------------------------
  // Springs, for movement that should read as weight rather than as a fade.
  // ---------------------------------------------------------------------------

  /// The cart bar landing after the first add. Light, one overshoot.
  static const SpringSpec land = SpringSpec(
    mass: 1,
    stiffness: 420,
    damping: 26,
  );

  /// A quantity stepping, a chip snapping to its new size. Tighter than [land]
  /// so a rapid series of taps does not look drunk.
  static const SpringSpec snap = SpringSpec(
    mass: 1,
    stiffness: 640,
    damping: 34,
  );

  /// A sheet or a panel settling into place. Heavier, slower, one overshoot.
  static const SpringSpec settle = SpringSpec(
    mass: 1.2,
    stiffness: 320,
    damping: 30,
  );

  /// A shared element in flight between two screens. Critically damped: an
  /// overshoot here would read as the photograph wobbling.
  static const SpringSpec travel = SpringSpec(
    mass: 1,
    stiffness: 380,
    damping: 39,
  );

  // ---------------------------------------------------------------------------
  // Gates and helpers.
  // ---------------------------------------------------------------------------

  /// True when the platform asks for reduced motion, or the test harness does.
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or nothing at all when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// The entrance delay for the item at [index], capped so a long list never
  /// takes long to arrive: the tenth item starts no later than the eighth.
  static Duration staggerAt(int index, {int max = 8}) =>
      stagger * (index < max ? index : max);

  /// The curve to hand a spring-driven animation's controller so its duration
  /// estimate matches the spring: used where a widget wants a curve and a
  /// duration rather than a simulation.
  static Curve curveFor(SpringSpec spring) => spring.curve;
}

/// A spring, written the way the motion designers wrote it: mass, stiffness,
/// damping. It can be handed to a physics-driven animation as a
/// [SpringDescription], or turned into a duration estimate for the widgets
/// that take a curve and a duration.
@immutable
class SpringSpec {
  const SpringSpec({
    required this.mass,
    required this.stiffness,
    required this.damping,
  });

  final double mass;
  final double stiffness;
  final double damping;

  SpringDescription get description =>
      SpringDescription(mass: mass, stiffness: stiffness, damping: damping);

  /// Damping ratio: 1 is critically damped (no overshoot), below 1 overshoots.
  double get dampingRatio => damping / (2 * _root(mass * stiffness));

  /// How long the spring takes to settle to within a pixel, for the widgets
  /// that want a duration. Derived from the spring itself rather than guessed,
  /// so the two never drift apart.
  Duration get duration {
    final simulation = SpringSimulation(description, 0, 1, 0);
    var t = 0.0;
    while (!simulation.isDone(t) && t < 2) {
      t += 1 / 240;
    }
    return Duration(milliseconds: (t * 1000).round());
  }

  /// A curve that matches the spring closely enough for a fade or a scale:
  /// the overshoot is preserved, the settle is not.
  Curve get curve =>
      dampingRatio >= 1 ? OtlobMotion.emphasised : OtlobMotion.press;

  static double _root(double value) {
    var x = value;
    if (x <= 0) {
      return 0;
    }
    for (var i = 0; i < 24; i++) {
      x = (x + value / x) / 2;
    }
    return x;
  }
}
