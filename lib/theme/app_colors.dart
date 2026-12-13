import 'package:flutter/material.dart';

/// Every colour in the app is sampled from the Figma frame captures.
///
/// The file used three near-identical corals on different screens
/// (#FF5C39, #F95738, #FF5A36). They are collapsed into [primary] here so a
/// single token drives the whole app.
abstract final class AppColors {
  static const Color primary = Color(0xFFFF6E54);
  static const Color primaryPressed = Color(0xFFE85F46);
  static const Color primarySoft = Color(0xFFFFF0F0);
  static const Color primaryTint = Color(0xFFFFF5F3);

  static const Color ink = Color(0xFF0A192F);
  static const Color inkSoft = Color(0xFF111827);
  static const Color body = Color(0xFF2C2C2C);
  static const Color muted = Color(0xFF9D9D9D);
  static const Color mutedBlue = Color(0xFF667799);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFFAFAFA);
  static const Color surfaceSoft = Color(0xFFF3F4F6);
  static const Color line = Color(0xFFE4E4E4);

  static const Color success = Color(0xFF14AE5C);
  static const Color successSoft = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFFF9E6);

  /// Pastel tints used by category tiles, brand chips and icon chips.
  static const Color tintPeach = Color(0xFFFFF7ED);
  static const Color tintPink = Color(0xFFFDF2F8);
  static const Color tintPurple = Color(0xFFF5F3FF);
  static const Color tintBlue = Color(0xFFEFF6FF);
  static const Color tintGreen = Color(0xFFECFDF5);
  static const Color tintYellow = Color(0xFFFFF9E6);
  static const Color tintRose = Color(0xFFFFF0F0);
  static const Color tintGrey = Color(0xFFF3F4F6);

  static const List<Color> tints = <Color>[
    tintPeach,
    tintPink,
    tintPurple,
    tintBlue,
    tintGreen,
    tintYellow,
    tintRose,
    tintGrey,
    primaryTint,
  ];
}
