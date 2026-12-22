import 'package:material_ui/material_ui.dart';

/// Tells the sections inside a page whether their page is the one on screen.
///
/// A tab is built once and kept alive, so its sections' entrances run at app
/// start, long before anyone opens that tab, and the reader meets a screen that
/// is already finished. This is how the shell says "this page is arriving now",
/// so every screen's staggered entrance plays when the page is actually shown.
///
/// A page that is pushed as a route has no scope around it and is visible from
/// the moment it is built; its entrance is gated on the route's own transition
/// instead.
class PageArrivalScope extends InheritedWidget {
  const PageArrivalScope({
    required this.visible,
    required super.child,
    super.key,
  });

  /// Whether this page is the one the reader is looking at.
  final bool visible;

  static bool of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<PageArrivalScope>();
    // No scope: a page on its own, which is visible by definition.
    return scope?.visible ?? true;
  }

  @override
  bool updateShouldNotify(PageArrivalScope oldWidget) =>
      oldWidget.visible != visible;
}
