import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';

/// The type scale, read off the captures. Poppins only: one family, and the
/// weight carries the hierarchy.
///
/// The rule the app follows, in one place so a new screen inherits it rather
/// than inventing a fifth size:
///
///   display      28  w700  tracking -0.4   the one line a screen opens with
///   screenTitle  24  w700  tracking -0.3   a page's own name
///   section      17  w600  tracking -0.2   a block's heading
///   cardTitle    15  w600  tracking  0     the name of a thing
///   price        16  w600  tabular        what it costs
///   body         13  w400  tracking  0     prose
///   meta         12  w400  tracking  0     a second fact: counts, ratings
///   label        11  w500  tracking  0.6   small capitals over a block
///   button       15  w600  tracking  0     the one action on a screen
///
/// Two rules come with it:
///
/// * Numbers that change are set in tabular figures ([price], [metaTabular]).
///   A price that reflows when it goes from 240 to 1,240, or a count that
///   shifts when it goes from 9 to 10, reads as a layout that is not sure of
///   itself. The widths are fixed, so the column stays a column.
/// * A label inside a card is [cardTitle] or [price] and belongs to the thing
///   it is on; a label under a card is [meta] and belongs to the row. A chip
///   is [label]. Nothing in a card is set in [label] and nothing under a card
///   is set in [cardTitle]: that is what stops a caption from reading as a
///   title, and it is the difference the reader feels without being able to
///   name it.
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
    letterSpacing: -0.4,
    color: OtlobColors.ink,
  );

  static const TextStyle screenTitle = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 24,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: OtlobColors.ink,
  );

  static const TextStyle section = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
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
    // Tabular: a price that changes a digit must not change its width.
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    color: OtlobColors.ink,
  );

  /// A count, a total or a rating: the same fixed widths as a price, at the
  /// size a second fact is set at.
  static const TextStyle metaTabular = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    color: OtlobColors.muted,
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
