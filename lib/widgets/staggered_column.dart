import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';

/// A [Column] whose children arrive one after another, [gap] apart.
///
/// The screen keeps writing a plain list of widgets; the rhythm lives here, so
/// every screen that uses it staggers at the same 55ms the rest of the app
/// uses. Spacers are not given a step, so a gap between two blocks does not
/// push the block after it back.
class StaggeredColumn extends StatelessWidget {
  const StaggeredColumn({
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.gap = AppMotion.stagger,
    this.offset = 12,
    super.key,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final Duration gap;
  final double offset;

  @override
  Widget build(BuildContext context) {
    var step = 0;
    final staggered = <Widget>[];
    for (final child in children) {
      if (child is SizedBox) {
        staggered.add(child);
        continue;
      }
      staggered.add(
        FadeSlideIn(delay: gap * step, offset: offset, child: child),
      );
      step++;
    }
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisAlignment: mainAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: staggered,
    );
  }
}
