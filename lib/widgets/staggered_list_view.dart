import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import 'fade_slide_in.dart';

/// A [ListView] whose children arrive one after another, [gap] apart.
///
/// The same rhythm as [StaggeredColumn], for the screens that scroll. Spacers
/// take no step, so a gap between two blocks does not delay the block after it.
class StaggeredListView extends StatelessWidget {
  const StaggeredListView({
    required this.children,
    this.padding,
    this.physics,
    this.gap = AppMotion.stagger,
    this.offset = 12,
    super.key,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final Duration gap;
  final double offset;

  @override
  Widget build(BuildContext context) {
    int step = 0;
    final List<Widget> staggered = <Widget>[];
    for (final Widget child in children) {
      if (child is SizedBox) {
        staggered.add(child);
        continue;
      }
      staggered.add(
        FadeSlideIn(
          delay: gap * step,
          offset: offset,
          child: child,
        ),
      );
      step++;
    }
    return ListView(
      padding: padding,
      physics: physics,
      children: staggered,
    );
  }
}
