import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';

/// Slows every entrance for motion recordings only: built with
/// `--dart-define=MOTION_SCALE=4`, every entrance and every page crossfade
/// takes four times as long, so a recording at six frames a second still shows
/// the order things arrive in. One in every shipped build.
const int _captureScale = int.fromEnvironment('MOTION_SCALE', defaultValue: 1);
const double kMotionCaptureScale =
    _captureScale < 1 ? 1 : _captureScale * 1.0;

/// The motion names the screens already use, pointed at [OtlobMotion].
///
/// Screens never invent a duration. They ask for one of these, so a press, a
/// page change and a list entrance all move at the same speed.
abstract final class AppMotion {
  static const Duration instant = OtlobMotion.instant;
  static const Duration fast = OtlobMotion.fast;
  static const Duration base = OtlobMotion.base;
  static const Duration slow = OtlobMotion.slow;
  static const Duration page = OtlobMotion.page;
  static const Duration stagger = OtlobMotion.stagger;
  static const Duration skeleton = OtlobMotion.skeleton;

  /// The shared-element duration, kept under its older name.
  static const Duration hero = OtlobMotion.page;

  static const Curve enter = OtlobMotion.enter;
  static const Curve exit = OtlobMotion.exit;
  static const Curve press = OtlobMotion.press;
  static const Curve emphasised = OtlobMotion.emphasised;
  static const Curve linear = OtlobMotion.linear;
  static const Curve loop = OtlobMotion.loop;

  static const SpringSpec land = OtlobMotion.land;
  static const SpringSpec snap = OtlobMotion.snap;
  static const SpringSpec settle = OtlobMotion.settle;
  static const SpringSpec travel = OtlobMotion.travel;

  static bool reduced(BuildContext context) => OtlobMotion.reduced(context);

  static Duration of(BuildContext context, Duration duration) =>
      OtlobMotion.of(context, duration);

  static Duration staggerAt(int index, {int max = 8}) =>
      OtlobMotion.staggerAt(index, max: max);
}
