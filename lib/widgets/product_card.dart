import 'package:flutter/material.dart';

import '../models/product.dart';
import '../motion/app_motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/currency.dart';
import 'press_scale.dart';

/// The two column grid card, drawn the way the frames draw it: the photograph
/// fills the top of the card edge to edge with the label chip sitting on it,
/// then the brand line, the name, and the price with the add button.
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
    this.badgeLabel,
    this.showBrandLine = true,
    this.insetImage = false,
    super.key,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  /// What the chip on the photograph reads. The frames label Home's cards with
  /// the category and the filter screens' cards with the brand.
  final String? badgeLabel;

  /// The filter frames print the brand in orange above the name.
  final bool showBrandLine;

  /// The filter frames set the photograph inside the card with a margin and
  /// its own corners, instead of running it edge to edge.
  final bool insetImage;

  @override
  Widget build(BuildContext context) {
    final Color tint = AppColors.tints[product.tint % AppColors.tints.length];
    return PressScale(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.all(insetImage ? 8 : 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(insetImage ? 12 : 0),
                child: SizedBox(
              height: insetImage ? 121 : 104,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (product.imageAsset != null)
                    Hero(
                      tag: 'product-image-${product.id}',
                      child: Image.asset(
                        product.imageAsset!,
                        fit: BoxFit.cover,
                        frameBuilder: (
                          BuildContext context,
                          Widget child,
                          int? frame,
                          bool wasSynchronouslyLoaded,
                        ) {
                          if (wasSynchronouslyLoaded || AppMotion.reduced(context)) {
                            return child;
                          }
                          return AnimatedOpacity(
                            opacity: frame == null ? 0 : 1,
                            duration: AppMotion.base,
                            curve: AppMotion.enter,
                            child: child,
                          );
                        },
                        errorBuilder: (_, __, ___) => _Pictogram(
                          icon: product.icon,
                          tint: tint,
                        ),
                      ),
                    )
                  else
                    _Pictogram(icon: product.icon, tint: tint),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.ink.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badgeLabel ?? product.brand,
                        style: AppTextStyles.meta.copyWith(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
                ),
              ),
            ),
            // Flexible bounds the inner column, which needs a finite height
            // because it pushes the price row to the bottom. Row 146.
            Flexible(
              child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (showBrandLine)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        product.brand.toUpperCase(),
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.primary,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5, height: 1.25),
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: <Widget>[
                            Text(
                              '${product.price}',
                              style: AppTextStyles.price.copyWith(fontSize: 17),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'EGP',
                              style: AppTextStyles.meta.copyWith(fontSize: 10),
                            ),
                            if (product.isDiscounted)
                              Padding(
                                padding: const EdgeInsets.only(left: 5),
                                child: Text(
                                  formatEgp(product.oldPrice!),
                                  style: AppTextStyles.meta.copyWith(
                                    fontSize: 9.5,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Add ${product.name} to cart',
                        child: PressScale(
                          onTap: onAdd,
                          scale: 0.88,
                          child: Container(
                            width: 29,
                            height: 29,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_rounded, size: 17, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The tinted fallback for an item the design has no photograph for.
class _Pictogram extends StatelessWidget {
  const _Pictogram({required this.icon, required this.tint});

  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tint,
      alignment: Alignment.center,
      child: Icon(icon, size: 34, color: AppColors.ink.withValues(alpha: 0.55)),
    );
  }
}
