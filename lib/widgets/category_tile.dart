import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/components/live_icon.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/identity_tile.dart';

/// The large tinted tile used in the Explore categories grid.
class CategoryTile extends StatelessWidget {
  const CategoryTile({required this.category, required this.onTap, super.key});

  final CategoryItem category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FocusRing(
      onTap: onTap,
      child: Container(
        height: 74,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.tints[category.tint % AppColors.tints.length],
          borderRadius: BorderRadius.circular(OtlobRadius.field),
        ),
        child: Row(
          children: <Widget>[
            LiveIcon(
              builder: (Color? color) =>
                  CategoryGlyph(id: category.id, size: 26, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle.copyWith(fontSize: 13.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Brand row with the letter avatar and chevron, used on Explore.
class BrandListRow extends StatelessWidget {
  const BrandListRow({
    required this.brand,
    required this.productCount,
    required this.onTap,
    super.key,
  });

  final Brand brand;
  final int productCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FocusRing(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.card),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          children: <Widget>[
            // Each brand's own letter on its own tint: two brands sharing a
            // tile is the same defect as two restaurants sharing one.
            IdentityTile(name: brand.name, size: 56, radius: 16, fontSize: 18),
            const SizedBox(width: 12),
            Expanded(child: Text(brand.name, style: AppTextStyles.cardTitle)),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
