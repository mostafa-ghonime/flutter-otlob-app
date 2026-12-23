import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/widgets/app_bottom_nav.dart';

/// The app's snackbars, in one place, because their life and their position
/// are two decisions that must not be made per call site.
///
/// Position: floating, and lifted clear of the bottom of the screen. A snackbar
/// pinned to the bottom sits exactly on top of the next screen's primary button
/// and swallows the tap for as long as it lives, which is how a working button
/// becomes a dead one.
///
/// Life: a plain confirmation lasts two seconds, because there is nothing to do
/// with it. A snackbar that carries an action lasts six, because the person has
/// to read it, decide, and reach for the action, and a two-second undo is the
/// same as no undo.
abstract final class OtlobSnack {
  /// How far above the bottom of the body a floating snackbar must sit so that
  /// it can never come to rest on the thing the screen wants pressed.
  ///
  /// Derived from the chrome rather than chosen: every page keeps its primary
  /// action in a band above the bottom bar, padded by [AppBottomNav.clearance]
  /// plus the 12 the cart leaves above it, and the action itself is a
  /// [PrimaryButton] at its default height. The lift is that band, the action
  /// and a gap, so a message floats above the button instead of landing on its
  /// top edge. The first version of this file used 132, which is exactly
  /// where the cart's foot padding puts a button: the snackbar came to rest on
  /// "Browse the menu" with zero clearance, and on a full cart it landed
  /// across "Place order".
  static const double lift =
      AppBottomNav.clearance + 12 + _primaryActionHeight + 16;

  /// [PrimaryButton]'s default height. Written here because the class exposes
  /// it per instance; a screen that draws a taller button passes its own lift.
  static const double _primaryActionHeight = 54;

  /// A message with nothing to act on.
  static SnackBar message(String text, {double? lift}) {
    return SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(16, 0, 16, lift ?? OtlobSnack.lift),
      duration: const Duration(seconds: 2),
    );
  }

  /// A message the person can act on, such as taking a removal back.
  static SnackBar withAction({
    required String text,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, lift),
      duration: const Duration(seconds: 6),
      action: SnackBarAction(label: actionLabel, onPressed: onAction),
    );
  }
}
