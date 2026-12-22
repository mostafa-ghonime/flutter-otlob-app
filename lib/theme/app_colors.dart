import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';

/// The colour names the screens already use.
///
/// The values live in [OtlobColors] now, so there is one place to change them.
/// This class stays as the alias layer while the screens are still written
/// against it, and it disappears when the components are rebuilt.
abstract final class AppColors {
  static const Color primary = OtlobColors.brand;
  static const Color primaryPressed = OtlobColors.brandPressed;
  static const Color primaryStrong = OtlobColors.brandStrong;
  static const Color onPrimary = OtlobColors.onBrand;
  static const Color primarySoft = OtlobColors.brandSoft;
  static const Color primaryTint = OtlobColors.brandTint;

  static const Color ink = OtlobColors.ink;
  static const Color inkSoft = OtlobColors.inkSoft;
  static const Color body = OtlobColors.body;
  static const Color muted = OtlobColors.muted;
  static const Color mutedBlue = OtlobColors.mutedBlue;

  static const Color surface = OtlobColors.surface;
  static const Color surfaceAlt = OtlobColors.surfaceAlt;
  static const Color surfaceSoft = OtlobColors.surfaceSoft;
  static const Color line = OtlobColors.line;

  /// The warm placeholder pair (see [OtlobColors.placeholderBase]).
  static Color get placeholderBase => OtlobColors.placeholderBase;
  static Color get placeholderLight => OtlobColors.placeholderLight;

  static const Color success = OtlobColors.success;
  static const Color successSoft = OtlobColors.successSoft;

  static const Color statusProcessing = OtlobColors.statusProcessing;
  static const Color statusProcessingSoft = OtlobColors.statusProcessingSoft;
  static const Color statusDelivered = OtlobColors.statusDelivered;
  static const Color statusDeliveredSoft = OtlobColors.statusDeliveredSoft;
  static const Color statusCancelled = OtlobColors.statusCancelled;
  static const Color statusCancelledSoft = OtlobColors.statusCancelledSoft;
  static const Color warning = OtlobColors.warning;
  static const Color warningSoft = OtlobColors.warningSoft;
  static const Color danger = OtlobColors.danger;

  static const Color tintPeach = OtlobColors.tintPeach;
  static const Color tintPink = OtlobColors.tintPink;
  static const Color tintPurple = OtlobColors.tintPurple;
  static const Color tintBlue = OtlobColors.tintBlue;
  static const Color tintGreen = OtlobColors.tintGreen;
  static const Color tintYellow = OtlobColors.tintYellow;
  static const Color tintRose = OtlobColors.tintRose;
  static const Color tintGrey = OtlobColors.tintGrey;

  static const List<Color> tints = OtlobColors.tints;
}
