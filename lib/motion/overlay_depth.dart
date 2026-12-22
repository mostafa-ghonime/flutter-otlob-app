import 'package:material_ui/material_ui.dart';

/// How many sheets and dialogs are open over the app.
///
/// The bar is part of the frame, so when something modal rises over it the
/// frame has to step back: the bar sinks a few points and dims, which is what
/// tells the eye the sheet is in front of the app rather than beside it. One
/// counter, watched by the bar, so every sheet and every dialog gets the same
/// answer without any of them knowing the bar exists.
abstract final class OverlayDepth {
  static final ValueNotifier<int> depth = ValueNotifier<int>(0);
}

/// Counts the routes that are not pages: a modal bottom sheet and a dialog are
/// both popup routes, so both are caught here.
class OverlayDepthObserver extends NavigatorObserver {
  void _changed(int delta) {
    final int next = OverlayDepth.depth.value + delta;
    OverlayDepth.depth.value = next < 0 ? 0 : next;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute<dynamic>) {
      _changed(1);
    }
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute<dynamic>) {
      _changed(-1);
    }
    super.didPop(route, previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute<dynamic>) {
      _changed(-1);
    }
    super.didRemove(route, previousRoute);
  }
}
