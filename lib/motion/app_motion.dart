import 'package:flutter/material.dart';

/// The app's motion system: one place for every duration and curve, and one
/// place that answers whether motion is allowed at all.
///
/// Screens never invent a duration. They ask for one of these, so a press, a
/// page change and a list entrance all move at the same speed and the whole
/// app reads as one product instead of a set of widgets.
abstract final class AppMotion {
  /// A tap answering back.
  static const Duration fast = Duration(milliseconds: 130);

  /// A list entering, a state changing.
  static const Duration base = Duration(milliseconds: 240);

  /// A page arriving.
  static const Duration slow = Duration(milliseconds: 360);

  /// The gap between two items of a staggered list.
  static const Duration stagger = Duration(milliseconds: 55);

  /// How long a hero photograph takes to travel between two screens.
  static const Duration hero = Duration(milliseconds: 380);

  /// Entrances: fast at the start, settled at the end.
  static const Curve enter = Curves.easeOutCubic;

  /// Exits: the mirror of [enter].
  static const Curve exit = Curves.easeInCubic;

  /// Press feedback: overshoots a touch so the surface feels physical.
  static const Curve press = Curves.easeOutBack;

  /// Page changes: no bounce, no drag at either end.
  static const Curve emphasised = Cubic(0.2, 0, 0, 1);

  /// True when the platform asks for reduced motion, or the test harness does.
  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);

  /// [duration], or nothing at all when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// The entrance delay for the item at [index], capped so a long list never
  /// takes long to arrive.
  static Duration staggerAt(int index, {int max = 8}) =>
      stagger * (index < max ? index : max);
}
