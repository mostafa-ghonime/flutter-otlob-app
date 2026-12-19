import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';

/// The type scale, read off the captures. Poppins only: one family, and the
/// weight carries the hierarchy.
abstract final class OtlobType {
  static const String family = 'Poppins';

  /// How far a display line or a control label scales when the reader asks for
  /// larger text.
  ///
  /// Prose scales all the way to 200%, because a paragraph has to be readable.
  /// A hero headline, a chip label or a section heading is read differently:
  /// past this point it stops being a headline and becomes a column of
  /// syllables, and it stops fitting in the space the design gives it. The
  /// decision is made once, here, rather than per widget, so the next screen
  /// inherits it instead of deciding again.
  static const double maxLabelScale = 1.3;

  /// The face that carries Arabic, declared once here so every style in the app
  /// falls back to it: a heading, a price, an address and an error message all
  /// render in the language the data arrives in without a per-widget fix.
  static const String arabicFamily = 'NotoSansArabic';

  /// Latin first, Arabic second. Order matters: Poppins draws the Latin and the
  /// Arabic face draws everything Poppins has no glyph for.
  static const List<String> fallback = <String>[arabicFamily, 'Roboto'];

  static const TextStyle display = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: OtlobColors.ink,
  );

  static const TextStyle screenTitle = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 24,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: OtlobColors.ink,
  );

  static const TextStyle section = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: OtlobColors.ink,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: OtlobColors.ink,
  );

  static const TextStyle price = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: OtlobColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 13,
    height: 1.55,
    fontWeight: FontWeight.w400,
    color: OtlobColors.body,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 13,
    height: 1.55,
    fontWeight: FontWeight.w400,
    color: OtlobColors.muted,
  );

  static const TextStyle meta = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: OtlobColors.muted,
  );

  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: OtlobColors.mutedBlue,
    letterSpacing: 0.6,
  );

  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}
