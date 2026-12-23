import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/routes.dart';

/// The pop the screens actually want.
///
/// `Navigator.maybePop` did nothing when there was nothing behind the screen.
/// go_router's `pop` throws instead, so the guard lives here rather than being
/// repeated at twenty call sites.
extension RouterPop on BuildContext {
  void popIfPossible() {
    if (canPop()) {
      pop();
      return;
    }
    // A screen reached by a link has nothing behind it, and a back control that
    // does nothing at all is a dead control. It goes to the app's front door
    // instead: the same place a person would have come from.
    go(AppRoutes.home);
  }
}
