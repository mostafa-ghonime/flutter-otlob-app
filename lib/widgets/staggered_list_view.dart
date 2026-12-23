import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';

/// A [ListView] whose children arrive one after another, [gap] apart.
///
/// The same rhythm as `StaggeredColumn`, for the screens that scroll. Spacers
/// take no step, so a gap between two blocks does not delay the block after it.
class StaggeredListView extends StatelessWidget {
  const StaggeredListView({
    required this.children,
    this.padding,
    this.physics,
    this.gap = AppMotion.stagger,
    this.offset = 12,
    this.solidCount = 0,
    super.key,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final Duration gap;
  final double offset;

  /// How many leading children are already on the page when it opens.
  ///
  /// A screen whose first block is its headline - the order's status, the
  /// amount owed - cannot arrive from nothing: a deep link, a restore and a
  /// push all have to show it on the first frame. Those blocks are painted in
  /// place, and the stagger starts after them.
  final int solidCount;

  @override
  Widget build(BuildContext context) {
    var step = 0;
    var placed = 0;
    final staggered = <Widget>[];
    for (final child in children) {
      if (child is SizedBox) {
        staggered.add(child);
        continue;
      }
      if (placed < solidCount) {
        staggered.add(child);
        placed++;
        continue;
      }
      staggered.add(
        FadeSlideIn(delay: gap * step, offset: offset, child: child),
      );
      placed++;
      step++;
    }
    return ListView(padding: padding, physics: physics, children: staggered);
  }
}
