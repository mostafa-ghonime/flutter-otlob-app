import 'package:flutter/material.dart';

import '../models/category_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The white rounded square the Home frame draws for a category: the pictogram
/// centred above the label, both inside the tile.
class CategorySquareTile extends StatelessWidget {
  const CategorySquareTile({required this.category, required this.onTap, super.key});

  final CategoryItem category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Measured off the frame: a 73 square white card with a 22 radius, no
    // border, and the label outside it, below. Row 141.
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 73,
        child: Column(
          children: <Widget>[
            Container(
              width: 73,
              height: 73,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              alignment: Alignment.center,
              child: Image.asset(
                category.imageAsset,
                width: 26,
                height: 26,
                errorBuilder: (_, __, ___) =>
                    Icon(category.icon, size: 24, color: AppColors.inkSoft),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.meta.copyWith(
                fontSize: 11,
                color: AppColors.inkSoft,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.tints[category.tint % AppColors.tints.length],
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? AppColors.primary : Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              category.imageAsset,
              width: 16,
              height: 16,
              errorBuilder: (_, __, ___) => Icon(category.icon, size: 14, color: AppColors.inkSoft),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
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
