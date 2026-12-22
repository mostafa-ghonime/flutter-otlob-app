import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/design_system/tokens/motion.dart';

/// A block that stands in for content that has not arrived, and says so.
///
/// The flat grey block the app used before was a blank wait: nothing on it said
/// whether the app was working. A shimmer sweep is the same block with a light
/// travelling across it, on the motion system's own clock, so the wait reads as
/// loading rather than as a screen that failed to draw.
///
/// It collapses to the flat block when the platform asks for reduced motion,
/// which also keeps a golden frame from catching the sweep at a random point.
class ShimmerBlock extends StatelessWidget {
  const ShimmerBlock({
    required this.height,
    this.width = double.infinity,
    this.radius = 16,
    super.key,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final block = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: OtlobColors.placeholderBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (OtlobMotion.reduced(context)) {
      return block;
    }
    return Shimmer.fromColors(
      // The block is darker than the page and the light is brighter than
      // it, so the wait is visible at rest and the sweep is visible in motion.
      baseColor: OtlobColors.placeholderBase,
      // A lighter step of the same warm, not towards white, and still below the
      // page's own tone: a highlight that reaches the page colour makes the
      // block vanish at the peak of every pass.
      highlightColor: OtlobColors.placeholderLight,
      period: OtlobMotion.skeleton,
      direction: ShimmerDirection.ltr,
      child: block,
    );
  }
}
