import 'package:flutter/material.dart';

import '../models/category_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The large tinted tile used in the Explore categories grid.
class CategoryTile extends StatelessWidget {
  const CategoryTile({required this.category, required this.onTap, super.key});

  final CategoryItem category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 74,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.tints[category.tint % AppColors.tints.length],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: <Widget>[
            Image.asset(
              category.imageAsset,
              width: 26,
              height: 26,
              errorBuilder: (_, __, ___) =>
                  Icon(category.icon, size: 26, color: AppColors.ink.withValues(alpha: 0.6)),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.tints[brand.tint % AppColors.tints.length],
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                brand.initials,
                style: AppTextStyles.cardTitle.copyWith(fontSize: 13),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(brand.name, style: AppTextStyles.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    '$productCount items',
                    style: AppTextStyles.meta.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 22),
          ],
        ),
      ),
    );
  }
}
