import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/theme/app_colors.dart';

/// What a dish looks like when the catalogue has no photograph of it.
///
/// Not a grey rectangle standing in for a missing picture: the brand's coral
/// mixed into the paper and running to cream, with the dish's own category
/// drawn in the middle of it. A card with this in place of its picture keeps
/// the same radius, the same shadows, the same price line and the same coral
/// control, so a dish the catalogue never photographed is a sibling of one it
/// did rather than a lesser version of it.
class NoPhotoSurface extends StatelessWidget {
  const NoPhotoSurface({
    required this.category,
    this.glyphFraction = 0.30,
    super.key,
  });

  /// The category id the drawing is chosen by, matched case-insensitively.
  final String category;

  /// The drawing's size as a fraction of the surface's shorter side.
  final double glyphFraction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size box = constraints.biggest;
        final double shortest = box.shortestSide.isFinite
            ? box.shortestSide
            : 160;
        // A drawn mark is made for small sizes. On a large card the same
        // fraction is a drawing blown up past its linework, so the mark stops
        // growing at mark size and the surface carries the rest.
        final double glyph =
            (shortest * glyphFraction).clamp(24.0, 56.0);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                AppColors.primary.withValues(alpha: 0.22),
                AppColors.primary.withValues(alpha: 0.08),
                AppColors.surfaceAlt,
              ],
              stops: const <double>[0, 0.46, 1],
            ),
          ),
          child: Center(
            child: Container(
              width: glyph * 1.9,
              height: glyph * 1.9,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              child: CategoryGlyph(
                id: category.toLowerCase(),
                size: glyph,
                color: AppColors.primary,
              ),
            ),
          ),
        );
      },
    );
  }
}
