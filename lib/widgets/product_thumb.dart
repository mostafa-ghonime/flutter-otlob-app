import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The design's photograph of the item when it has one, otherwise the pastel
/// tint plus the design's pictogram. The photograph is cropped from the Figma
/// frame and bundled, so the card shows the same artwork the frame shows.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    required this.icon,
    required this.tint,
    this.imageAsset,
    this.label,
    this.size = 56,
    this.radius = 14,
    super.key,
  });

  final IconData icon;
  final int tint;
  final String? imageAsset;

  /// What the tile prints when the product has no photograph. The cart frame
  /// draws a neutral block carrying the product's name in this case.
  final String? label;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final Color tintColor = AppColors.tints[tint % AppColors.tints.length];
    // Photographs fill the tile; the design's pictograms sit inside it.
    final bool isPictogram = imageAsset != null && imageAsset!.contains('/icons/');
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: tintColor,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: imageAsset == null
          ? (label == null
              ? Icon(
                  icon,
                  size: size * 0.44,
                  color: AppColors.ink.withValues(alpha: 0.62),
                )
              : Container(
                  color: AppColors.tintGrey,
                  alignment: Alignment.center,
                  padding: EdgeInsets.all(size * 0.10),
                  child: Text(
                    label!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 12, height: 1.25),
                  ),
                ))
          : Padding(
              padding: EdgeInsets.all(isPictogram ? size * 0.18 : 0),
              child: Image.asset(
                imageAsset!,
                width: size,
                height: size,
                fit: isPictogram ? BoxFit.contain : BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  icon,
                  size: size * 0.44,
                  color: AppColors.ink.withValues(alpha: 0.62),
                ),
              ),
            ),
    );
  }
}
