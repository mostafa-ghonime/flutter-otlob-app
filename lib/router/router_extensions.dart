import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The pop the screens actually want.
///
/// `Navigator.maybePop` did nothing when there was nothing behind the screen.
/// go_router's `pop` throws instead, so the guard lives here rather than being
/// repeated at twenty call sites.
extension RouterPop on BuildContext {
  void popIfPossible() {
    if (canPop()) {
      pop();
    }
  }
}
