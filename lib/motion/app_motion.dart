import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';

/// The motion names the screens already use, pointed at [OtlobMotion].
///
/// Screens never invent a duration. They ask for one of these, so a press, a
/// page change and a list entrance all move at the same speed.
abstract final class AppMotion {
  static const Duration fast = OtlobMotion.fast;
  static const Duration base = OtlobMotion.base;
  static const Duration slow = OtlobMotion.slow;
  static const Duration stagger = OtlobMotion.stagger;
  static const Duration hero = OtlobMotion.hero;

  static const Curve enter = OtlobMotion.enter;
  static const Curve exit = OtlobMotion.exit;
  static const Curve press = OtlobMotion.press;
  static const Curve emphasised = OtlobMotion.emphasised;

  static bool reduced(BuildContext context) => OtlobMotion.reduced(context);

  static Duration of(BuildContext context, Duration duration) =>
      OtlobMotion.of(context, duration);

  static Duration staggerAt(int index, {int max = 8}) =>
      OtlobMotion.staggerAt(index, max: max);
}
