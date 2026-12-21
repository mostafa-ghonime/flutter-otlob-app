import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/design_system/brand/category_object.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The categories as a bento rather than a table.
///
/// A uniform grid says every category matters the same. They do not: one of
/// them is what most of the menu is, and it should be the thing the eye lands
/// on first. So the first tile takes the full width and the height of two rows,
/// the next two sit beside each other, three share the row under them and the
/// last two close the block. Each tile carries its own pastel wash and its own
/// rendered object, so the grouping is carried by colour and size rather than
/// by a heading.
class CategoryBento extends StatelessWidget {
  const CategoryBento({
    required this.categories,
    required this.onTap,
    super.key,
  });

  final List<CategoryItem> categories;
  final void Function(CategoryItem category) onTap;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final List<CategoryItem> items = categories;
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    final List<Widget> rows = <Widget>[];
    int index = 0;

    // The tiles are fixed heights, so they have to grow when the reader asks
    // for larger text. Without this the words overflow the tile by a few
    // pixels at 1.0x on a 320 point screen and by 26 at 2.0x, which is the one
    // size a small phone actually is.
    final double textScale = MediaQuery.textScalerOf(context).scale(1);
    final double grow = (1 + (textScale - 1) * 0.7).clamp(1.0, 1.9);

    // The lead tile: the category the block is built around.
    rows.add(_tile(items[index++], height: 176 * grow, lead: true));

    void addRow(int count, double height) {
      if (index >= items.length) {
        return;
      }
      final List<CategoryItem> slice = items
          .skip(index)
          .take(count)
          .toList(growable: false);
      index += slice.length;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: _gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < slice.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: _gap),
                Expanded(child: _tile(slice[i], height: height)),
              ],
            ],
          ),
        ),
      );
    }

    addRow(2, 132 * grow);
    addRow(3, 120 * grow);
    addRow(2, 120 * grow);

    return Column(children: rows);
  }

  Widget _tile(
    CategoryItem category, {
    required double height,
    bool lead = false,
  }) {
    // The tint is the object's own colour over paper, so the block's colour
    // logic comes from the food rather than from a palette of pastels.
    final Color wash = CategoryObject.tintFor(category.id);
    final int count = Catalog.productsForCategory(category.id).length;
    return FocusRing(
      onTap: () => onTap(category),
      child: Container(
        height: height,
        padding: EdgeInsets.all(lead ? 18 : 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[wash, Color.lerp(wash, AppColors.surface, 0.42)!],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.surface.withValues(alpha: 0.75)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            // The stage: a soft pool of light on the tile's floor, so the
            // object stands in a place rather than floating on a colour.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: height * 0.62,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(lead ? 0.35 : 0, 0.72),
                      radius: 0.85,
                      colors: <Color>[
                        Colors.white.withValues(alpha: 0.55),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _content(category, count, lead, height),
          ],
        ),
      ),
    );
  }

  Widget _content(CategoryItem category, int count, bool lead, double height) {
    if (lead) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child: _words(category, count, lead: true)),
          const SizedBox(width: 12),
          _object(size: 124, category: category.id),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        _object(size: height > 115 ? 54 : 46, category: category.id),
        _words(category, count, lead: false),
      ],
    );
  }

  Widget _object({required double size, required String category}) {
    final String? asset = CategoryObject.assetFor(category);
    if (asset == null) {
      return _glyph(size: size, category: category);
    }
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // A contact shadow, so the object sits on the tile's floor instead of
          // being a sticker on its colour.
          Positioned(
            bottom: size * 0.04,
            child: Container(
              width: size * 0.52,
              height: size * 0.10,
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(size),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.10),
                    blurRadius: size * 0.14,
                  ),
                ],
              ),
            ),
          ),
          Image.asset(
            asset,
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ],
      ),
    );
  }

  Widget _glyph({required double size, required String category}) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: CategoryGlyph(
          id: category,
          size: size * 0.6,
          color: AppColors.ink,
        ),
      ),
    );
  }

  Widget _words(CategoryItem category, int count, {required bool lead}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          category.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.cardTitle.copyWith(
            fontSize: lead ? 22 : 14.5,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          count == 1 ? '1 dish' : '$count dishes',
          // On a 320 point screen a narrow tile leaves about sixty points of
          // line, and "12 dishes" wraps to two lines there and pushes the tile
          // over its own height. One line, cut, is the honest fit.
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.meta.copyWith(
            fontSize: lead ? 12 : 10.5,
            color: AppColors.ink.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}
