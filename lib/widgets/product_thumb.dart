import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The design's photograph of the item when it has one, otherwise the pastel
/// tint plus the design's pictogram. The photograph is cropped from the Figma
/// frame and bundled, so the card shows the same artwork the frame shows.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    required this.icon,
    required this.tint,
    this.imageAsset,
    this.size = 56,
    this.radius = 14,
    super.key,
  });

  final IconData icon;
  final int tint;
  final String? imageAsset;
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
          ? Icon(
              icon,
              size: size * 0.44,
              color: AppColors.ink.withValues(alpha: 0.62),
            )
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
