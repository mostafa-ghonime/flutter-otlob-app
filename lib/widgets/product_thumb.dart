import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The design uses photography. This build ships without image assets, so each
/// item is drawn as its pastel tint plus a Material icon, which renders the
/// same everywhere and needs no extra font.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    required this.icon,
    required this.tint,
    this.size = 56,
    this.radius = 14,
    super.key,
  });

  final IconData icon;
  final int tint;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.tints[tint % AppColors.tints.length],
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.44,
        color: AppColors.ink.withValues(alpha: 0.62),
      ),
    );
  }
}
