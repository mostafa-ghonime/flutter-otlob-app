import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/catalog_photo.dart';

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
    this.counts = const <String, int>{},
    super.key,
  });

  final List<CategoryItem> categories;

  /// The shop's own dish count per category id. A category with no entry has
  /// no count yet, and then the tile prints no number: an empty line is
  /// honest, a zero would be a claim the shop never made.
  final Map<String, int> counts;
  final void Function(CategoryItem category) onTap;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final items = categories;
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    final rows = <Widget>[];
    var index = 0;

    // The tiles are fixed heights, so they have to grow when the reader asks
    // for larger text. Without this the words overflow the tile by a few
    // pixels at 1.0x on a 320 point screen and by 26 at 2.0x, which is the one
    // size a small phone actually is.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final grow = (1 + (textScale - 1) * 0.7).clamp(1.0, 1.9);

    // The lead tile: the category the block is built around.
    rows.add(_tile(items[index++], height: 176 * grow, lead: true));

    void addRow(int count, double height) {
      if (index >= items.length) {
        return;
      }
      final slice = items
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
    final wash = CategoryTint.of(category.id);
    final count = counts[category.id];
    // A mark is drawn for 24 to 50 points. The lead tile is 176 tall and its
    // mark was 118, which is a drawing blown up past what its linework can
    // carry: the lid stops meeting the body, the straw becomes a capsule. So
    // the large stage carries the shop's own photograph of the category, and
    // a category the shop sends no picture for keeps the drawn mark.
    final photo = lead ? category.pictureUrl : null;
    return FocusRing(
      onTap: () => onTap(category),
      child: Container(
        height: height,
        padding: photo == null ? EdgeInsets.all(lead ? 18 : 12) : EdgeInsets.zero,
        clipBehavior: photo == null ? Clip.none : Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: photo == null
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[wash, Color.lerp(wash, AppColors.surface, 0.42)!],
                )
              : null,
          color: photo == null ? null : AppColors.ink,
          borderRadius: BorderRadius.circular(OtlobRadius.card),
          border: Border.all(color: AppColors.surface.withValues(alpha: 0.75)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: photo != null
            ? _photoStage(photo, category, count)
            : Stack(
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

  /// The lead tile as a photograph, with the words on an ink floor.
  ///
  /// The floor is strong under the words and clear by the top right, so the
  /// picture is still a picture and the words sit on something solid rather
  /// than on whatever part of the photograph happens to be behind them.
  Widget _photoStage(String photo, CategoryItem category, int? count) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // The picture's own colour under the picture. Until the decode lands
        // the tile shows the category's wash rather than the grey of an empty
        // frame, so the moment before the photograph reads as the dish
        // arriving and not as a placeholder.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                CategoryTint.of(category.id),
                Color.lerp(
                  CategoryTint.of(category.id),
                  AppColors.ink,
                  0.35,
                )!,
              ],
            ),
          ),
        ),
        // The lead tile is the page width. Decoding the source at 1200 when
        // the tile draws at 358 is five times the bitmap for no visible
        // difference, and this is the largest picture on the screen.
        LayoutBuilder(
          builder: (context, constraints) =>
              CatalogPhoto(
            url: photo,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: <Color>[
                AppColors.ink.withValues(alpha: 0.90),
                AppColors.ink.withValues(alpha: 0.52),
                AppColors.ink.withValues(alpha: 0),
              ],
              stops: const <double>[0, 0.44, 0.80],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle.copyWith(
                  fontSize: 22,
                  height: 1.15,
                  color: OtlobColors.cream,
                ),
              ),
              if (count != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  count == 1 ? '1 dish' : '$count dishes',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.meta.copyWith(
                    fontSize: 12,
                    color: OtlobColors.cream.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _content(CategoryItem category, int? count, bool lead, double height) {
    if (lead) {
      return Row(
        children: <Widget>[
          Expanded(child: _words(category, count, lead: true)),
          const SizedBox(width: 12),
          _object(size: 124, category: category.glyph),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        _object(size: height > 115 ? 54 : 46, category: category.glyph),
        _words(category, count, lead: false),
      ],
    );
  }

  /// The category's own drawn mark, at the share the stage gives it.
  ///
  /// The lead cell's box is 124 and its mark is 118, which is 0.95 of the box;
  /// the smaller cells use the same ratio, so the block reads as one drawing at
  /// two sizes rather than as two different weights.
  Widget _object({required double size, required String category}) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: CategoryGlyph(
          id: category,
          size: size * 0.95,
          color: AppColors.ink,
        ),
      ),
    );
  }

  Widget _words(CategoryItem category, int? count, {required bool lead}) {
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
        if (count != null) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            count == 1 ? '1 dish' : '$count dishes',
            // On a 320 point screen a narrow tile leaves about sixty points of
            // line, and "12 dishes" wraps to two lines there and pushes the
            // tile over its own height. One line, cut, is the honest fit.
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(
              fontSize: lead ? 12 : 10.5,
              color: AppColors.ink.withValues(alpha: 0.55),
            ),
          ),
        ],
      ],
    );
  }
}
