import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Large tinted hero with the round overlay buttons from the design.
class HeroImage extends StatelessWidget {
  const HeroImage({
    required this.icon,
    required this.tint,
    this.imageAsset,
    this.height = 220,
    this.chip,
    this.onBack,
    this.onFavourite,
    this.onShare,
    this.isFavourite = false,
    super.key,
  });

  final IconData icon;
  final int tint;
  final String? imageAsset;
  final double height;
  final String? chip;
  final VoidCallback? onBack;
  final VoidCallback? onFavourite;
  final VoidCallback? onShare;
  final bool isFavourite;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: <Widget>[
          Container(
            width: double.infinity,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.tints[tint % AppColors.tints.length],
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            child: imageAsset == null
                ? Icon(
                    icon,
                    size: height * 0.34,
                    color: AppColors.ink.withValues(alpha: 0.55),
                  )
                : Image.asset(
                    imageAsset!,
                    width: double.infinity,
                    height: height,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      icon,
                      size: height * 0.34,
                      color: AppColors.ink.withValues(alpha: 0.55),
                    ),
                  ),
          ),
          Positioned(
            top: 14,
            left: 16,
            right: 16,
            child: Row(
              children: <Widget>[
                _CircleButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onTap: onBack,
                ),
                const Spacer(),
                if (onShare != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CircleButton(icon: Icons.ios_share_rounded, label: 'Share', onTap: onShare),
                  ),
                if (onFavourite != null)
                  _CircleButton(
                    icon: isFavourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    label: isFavourite ? 'Remove from favourites' : 'Add to favourites',
                    onTap: onFavourite,
                    color: isFavourite ? AppColors.primary : AppColors.ink,
                  ),
              ],
            ),
          ),
          if (chip != null)
            Positioned(
              left: 18,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  chip!,
                  style: AppTextStyles.meta.copyWith(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.color = AppColors.ink,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.94),
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
