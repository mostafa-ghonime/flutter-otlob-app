import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/components/live_icon.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/design_system/tokens/motion.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/design_system/components/label_type.dart';
import 'package:otlob_app/design_system/brand/category_object.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';

/// One category, as a tile whose width is its own name's.
///
/// The rail used to be four identical 73 point squares, which made four
/// categories of different lengths wear the same box and squeezed the long
/// names until they were ellipsised. A tile is now as wide as the word under
/// it needs, with 73 as the floor, so "Frappuccino" gets the room "Latte"
/// does not need and the row reads as a row of words rather than a row of
/// buttons.
///
/// The active tile is filled with ink, which is the one fill in the app that
/// carries text: the glyph goes to cream on it, and cream on ink is 14:1.
class CategorySquareTile extends StatefulWidget {
  const CategorySquareTile({
    required this.category,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final CategoryItem category;
  final VoidCallback onTap;

  /// Filled in ink. Home has no selected category, so it fills the tile under
  /// the finger instead; a screen that does select one passes it here.
  final bool selected;

  /// The widest a tile may get before its name is ellipsised.
  static const double maxWidth = 150;

  /// The narrowest, which is the frame's own square.
  static const double minWidth = 73;

  @override
  State<CategorySquareTile> createState() => _CategorySquareTileState();
}

class _CategorySquareTileState extends State<CategorySquareTile> {
  bool _pressed = false;

  /// The label's own width, measured with the style the label is drawn in.
  ///
  /// The tile used to ask an IntrinsicWidth for this, which works inside a
  /// bounded row and quietly collapses to the minimum inside an unbounded one:
  /// on the home screen every tile came out 73 points wide while the same tile
  /// measured its own width in a test. A measured width does not depend on what
  /// the parent hands down.
  double _labelWidth(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: widget.category.name, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  @override
  Widget build(BuildContext context) {
    final filled = widget.selected || _pressed;
    final labelColor = filled ? OtlobColors.cream : AppColors.inkSoft;
    final style = AppTextStyles.meta.copyWith(
      fontSize: 11,
      color: labelColor,
      fontWeight: filled ? FontWeight.w600 : FontWeight.w500,
    );
    final width = (_labelWidth(context, style) + 20).clamp(
      CategorySquareTile.minWidth,
      CategorySquareTile.maxWidth,
    );
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      // The tile answers the finger on the spring, not on a linear tween: it
      // gives a little and comes back, which is what makes a chip feel like a
      // piece of the page rather than a drawn rectangle.
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: OtlobMotion.of(context, OtlobMotion.snap.duration),
        curve: OtlobMotion.press,
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: OtlobMotion.of(context, OtlobMotion.fast),
                curve: OtlobMotion.press,
                height: CategorySquareTile.minWidth,
                width: width,
                decoration: BoxDecoration(
                  color: filled ? AppColors.ink : AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  // The tile is a stage, not a flat square: a pool of light
                  // where the object stands, so the object has a floor.
                  gradient: filled
                      ? null
                      : RadialGradient(
                          center: const Alignment(0, 0.55),
                          radius: 0.95,
                          colors: <Color>[
                            AppColors.surface,
                            Color.lerp(AppColors.surface, OtlobColors.surfaceSoft, 0.55)!,
                          ],
                        ),
                ),
                alignment: Alignment.center,
                // The tile is a stage for the app's own object, the same set
                // the Explore bento and the Brands band draw from. A category
                // the set does not know keeps its drawn glyph.
                child: CategoryObject.assetFor(widget.category.id) != null
                    ? Image.asset(
                        CategoryObject.assetFor(widget.category.id)!,
                        width: 46,
                        height: 46,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      )
                    : LiveIcon(
                        pulse: false,
                        builder: (Color? color) => CategoryGlyph(
                          id: widget.category.id,
                          size: 26,
                          color: filled ? OtlobColors.cream : color,
                        ),
                      ),
              ),
              const SizedBox(height: 9),
              // A label may scale less than body text, which is what keeps the
              // rail the same height at 200% instead of clipping the word.
              LabelType(
                child: Text(
                  widget.category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small pill used in the Home categories rail.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    required this.category,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final CategoryItem category;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return FocusRing(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.tints[category.tint % AppColors.tints.length],
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            LiveIcon(
              pulse: false,
              builder: (Color? color) =>
                  CategoryGlyph(id: category.id, size: 16, color: color),
            ),
            const SizedBox(width: 6),
            Text(
              category.name,
              style: AppTextStyles.meta.copyWith(
                color: selected ? Colors.white : AppColors.inkSoft,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Brand pill with the two letter avatar, used on Home.
class BrandChip extends StatelessWidget {
  const BrandChip({required this.brand, required this.onTap, super.key});

  final Brand brand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // The frame draws the brand row as plain text pills: no logo disc, no
    // border, 46 tall with a 12 radius. Row 141.
    return FocusRing(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          // A white pill on paper needs an edge, or the row reads as loose
          // words with gaps.
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(OtlobRadius.chip),
        ),
        child: Text(
          brand.name,
          style: AppTextStyles.meta.copyWith(
            color: AppColors.inkSoft,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
