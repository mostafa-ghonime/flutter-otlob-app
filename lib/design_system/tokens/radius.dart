import 'package:material_ui/material_ui.dart';

/// Corner radii, from the direction: a card is 20, a sheet is 28, a field is
/// 16, a chip is 12, and anything that reads as a capsule is [pill].
abstract final class OtlobRadius {
  static const double chip = 12;
  static const double field = 16;
  static const double card = 20;
  static const double sheet = 28;
  static const double pill = 999;

  /// A control's own corner - a checkbox, a radio - which is neither a card
  /// nor a capsule. One definition so the theme and the screens cannot drift.
  static const double control = 5;

  /// Kept for the screens written before the direction landed.
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 18;
}

/// The shape a dialog takes, in one place: the same corner the cards use.
abstract final class OtlobDialog {
  static const ShapeBorder shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(OtlobRadius.card)),
  );
}
