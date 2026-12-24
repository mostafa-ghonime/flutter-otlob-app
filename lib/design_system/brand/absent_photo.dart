import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/theme/app_colors.dart';

/// The state a photograph leaves behind when there is not one.
///
/// It is the mark on the paper surface, not a coloured block with a generic
/// icon: a product without a photograph should read as deliberate, the same way
/// the rest of the app reads, and never as a hole somebody forgot to fill. The
/// same widget answers for a file that fails to decode, because to the reader
/// that is the same situation.
class AbsentPhoto extends StatelessWidget {
  const AbsentPhoto({this.markFraction = 0.42, this.radius = 0, super.key});

  /// The mark's width as a fraction of the shorter side of the space it fills.
  final double markFraction;

  final double radius;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = constraints.biggest.shortestSide.isFinite
            ? constraints.biggest.shortestSide
            : 96.0;
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(radius),
          ),
          alignment: Alignment.center,
          // A neutral "no picture" mark, not the app's own logo: a column of
          // monograms reads as a brand pasted where a photograph should be.
          child: Icon(
            Icons.image_not_supported_outlined,
            size: shortest * markFraction,
            color: AppColors.muted.withValues(alpha: 0.45),
          ),
        );
      },
    );
  }
}
