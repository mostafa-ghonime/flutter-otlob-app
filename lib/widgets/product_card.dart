import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/card_meta.dart';
import 'package:otlob_app/widgets/press_scale.dart';

/// The two column grid card, drawn the way the frames draw it: the photograph
/// fills the top of the card edge to edge with the label chip sitting on it,
/// then the brand line, the name, and the price with the add button.
class ProductCard extends StatelessWidget {
  /// The height a card needs at the current text size.
  ///
  /// The card's words are set in the app's type and must not be shrunk to fit a
  /// box, so the box follows the text instead: at the default size this is the
  /// frame's own height, and at 200% it grows by what the words need.
  static double heightFor(BuildContext context, {required double base}) {
    final double scale = MediaQuery.textScalerOf(context).scale(14);
    return base + (scale - 14) * 11;
  }

  /// How many cards fit across at this text size.
  ///
  /// Two columns are right at the frame's own type. At a large accessibility
  /// size a half-width card cannot hold a two-line dish name and its price
  /// without clipping, so the grid becomes one column: the same composition,
  /// reflowed, rather than smaller words in a fixed box.
  static int columnsFor(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) > 18 ? 1 : 2;

  const ProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
    this.showBrandLine = true,
    this.insetImage = false,
    super.key,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  /// The filter frames print the brand in orange above the name.
  final bool showBrandLine;

  /// The filter frames set the photograph inside the card with a margin and
  /// its own corners, instead of running it edge to edge.
  final bool insetImage;

  @override
  Widget build(BuildContext context) {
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
                            frameBuilder:
                                (
                                  context,
                                  child,
                                  frame,
                                  wasSynchronouslyLoaded,
                                ) {
                                  if (wasSynchronouslyLoaded ||
                                      AppMotion.reduced(context)) {
                                    return child;
                                  }
                                  return AnimatedOpacity(
                                    opacity: frame == null ? 0 : 1,
                                    duration: AppMotion.base,
                                    curve: AppMotion.enter,
                                    child: child,
                                  );
                                },
                            errorBuilder: (_, _, _) => const AbsentPhoto(),
                          ),
                        )
                      else
                        const AbsentPhoto(),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: PhotoBrandTag(brand: product.brand),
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
                            color: AppColors.primaryStrong,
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
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 15.5,
                        height: 1.25,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(child: PriceLine(product: product)),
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
                              child: const Icon(
                                // Ink on coral is 6.38:1; white on coral is
                                // 2.76:1 and was the only place in the app
                                // still drawing a white control on the brand
                                // colour.
                                Icons.add_rounded,
                                size: 17,
                                color: AppColors.ink,
                              ),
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
