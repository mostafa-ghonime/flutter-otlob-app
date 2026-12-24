import 'package:material_ui/material_ui.dart';

/// Colour tokens, in the order a screen needs them: brand, text, surface,
/// status, then the pastel tints the cards use.
///
/// The values are the "Warm Precision" direction: paper rather than white,
/// ink rather than black, and the coral kept as a fill that carries dark text
/// instead of white. White on the coral measured 2.76:1; ink on it measures
/// 6.38:1, which is why [onBrand] exists and why nothing sets white text on
/// [brand].
abstract final class OtlobColors {
  /// The one coral. The captures had three near-identical ones on different
  /// screens (#FF5C39, #F95738, #FF5A36); they collapse into this.
  static const Color brand = Color(0xFFFF6E54);

  /// The coral that carries text and icons: 4.98:1 on white, where the fill
  /// coral is 2.76:1.
  static const Color brandStrong = Color(0xFFC93F22);
  static const Color brandPressed = Color(0xFFE85F46);

  /// The deep red the frames give a percentage offer and the header's dot,
  /// sampled #B52603. A deeper, browner red than [brandStrong]; it is the
  /// offer's own colour, not the app's.
  static const Color brandDeep = Color(0xFFB52603);

  /// The monogram's and the branch mark's ink. The drawn marks are darker
  /// than the app's [ink] on purpose: they are the mark's navy, not text.
  static const Color markInk = Color(0xFF16233A);
  static const Color brandSoft = Color(0xFFFFF0F0);
  static const Color brandTint = Color(0xFFFFF5F3);

  /// What sits on [brand]. Dark, not white.
  static const Color onBrand = Color(0xFF0A192F);

  static const Color ink = Color(0xFF0A192F);
  static const Color inkSoft = Color(0xFF111827);
  static const Color body = Color(0xFF2C2C2C);
  static const Color muted = Color(0xFF6B7280);
  static const Color mutedBlue = Color(0xFF667799);

  /// The mark's own cream, for the one place the interface needs the second
  /// brand colour: an accent drawn on the coral, where coral on coral would
  /// measure 1:1 and disappear.
  static const Color cream = Color(0xFFFBF7F1);

  /// Paper, not white: the page has warmth and a card reads as a sheet on it.
  static const Color paper = Color(0xFFFBF7F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFFBF7F2);
  static const Color surfaceSoft = Color(0xFFF4F0EA);
  static const Color line = Color(0xFFE6E0D7);

  /// The placeholder's base: the page's own cream, pulled down its own warm
  /// hue rather than towards ink.
  ///
  /// A placeholder drawn in the page's colour is not a placeholder - that was
  /// 1.03 to 1 - but mixing towards the navy ink put a cold grey (217, 216,
  /// 215) on a warm cream page, the only cold surface in the palette. Mixing
  /// towards a warm brown keeps the family and the measurement: this is
  /// (225, 216, 206), 1.32 to 1 against the page.
  static Color get placeholderBase =>
      Color.lerp(surfaceAlt, const Color(0xFF785A40), 0.20)!;

  /// The lighter step of the same cream that travels across it. Kept under the
  /// page's own tone, so the block is never invisible at the top of a pass.
  static Color get placeholderLight =>
      Color.lerp(placeholderBase, const Color(0xFFF7EEE2), 0.55)!;

  static const Color success = Color(0xFF0F7A42);
  static const Color successSoft = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFFF9E6);
  static const Color danger = Color(0xFFB3261E);

  // The status set, derived from the palette above rather than invented per
  // chip. Three states, three meanings, and each one measured on the tint it
  // sits on, so the next state added is a choice already made:
  //
  //   processing  brandStrong on brandSoft   4.62:1  something is happening
  //   delivered   success on successSoft     5.02:1  finished, nothing to do
  //   cancelled   body on tintGrey           4.71:1  stopped, kept in history
  //
  // Amber was in the processing slot for one revision, invented for that chip.
  // It is gone: the palette has no amber, and a status colour that is not in
  // the palette is a colour nobody can re-derive.
  static const Color statusProcessing = brandStrong;
  static const Color statusProcessingSoft = brandSoft;
  static const Color statusDelivered = success;
  static const Color statusDeliveredSoft = successSoft;
  static const Color statusCancelled = body;
  static const Color statusCancelledSoft = tintGrey;

  static const Color tintPeach = Color(0xFFFFF7ED);
  static const Color tintPink = Color(0xFFFDF2F8);
  static const Color tintPurple = Color(0xFFF5F3FF);
  static const Color tintBlue = Color(0xFFEFF6FF);
  static const Color tintGreen = Color(0xFFECFDF5);
  static const Color tintYellow = Color(0xFFFFF9E6);
  static const Color tintRose = Color(0xFFFFF0F0);
  static const Color tintGrey = Color(0xFFF4F0EA);

  /// Indexed by the `tint` field the catalog carries, so a card's colour is
  /// data rather than a switch in the widget.
  static const List<Color> tints = <Color>[
    tintPeach,
    tintPink,
    tintPurple,
    tintBlue,
    tintGreen,
    tintYellow,
    tintRose,
    tintGrey,
    brandTint,
  ];
}
