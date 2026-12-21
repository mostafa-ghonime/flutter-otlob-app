import 'package:material_ui/material_ui.dart';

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
  /// The lift that clears a bottom bar or a pinned action.
  /// The lift that clears a bottom bar. The bar is about 110 tall with its
  /// margin, so the message floats in its own band above it instead of
  /// landing across the row the reader was on.
  static const EdgeInsets _clearance = EdgeInsets.fromLTRB(16, 0, 16, 132);

  /// A message with nothing to act on.
  static SnackBar message(String text) {
    return SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      margin: _clearance,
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
      margin: _clearance,
      duration: const Duration(seconds: 6),
      action: SnackBarAction(label: actionLabel, onPressed: onAction),
    );
  }
}
