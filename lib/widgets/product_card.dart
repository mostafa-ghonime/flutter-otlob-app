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
class ProductCard extends StatefulWidget {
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
    super.key,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  /// The filter frames print the brand in orange above the name.
  final bool showBrandLine;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  /// Ticks on every add, so the price and the button answer the same finger
  /// in one movement instead of the button alone acknowledging it.
  bool _bumped = false;

  void _add() {
    widget.onAdd();
    setState(() => _bumped = true);
    Future<void>.delayed(const Duration(milliseconds: 140), () {
      if (mounted) {
        setState(() => _bumped = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    return PressScale(
      onTap: widget.onTap,
      scale: 0.965,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          // A card is a surface with weight, not a white rectangle with a
          // line round it: a paper-to-white gradient under three shadows of
          // different reach, which is what makes it sit above the page.
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[AppColors.surface, AppColors.surfaceAlt],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line.withValues(alpha: 0.85)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.06),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.04),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // The photograph runs edge to edge and takes the card's own top
            // corners with it. One treatment for every grid in the app: a card
            // that insets its picture on one screen and not on another reads
            // as two designs, and an unclipped picture squares off a corner
            // that the card rounds.
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: SizedBox(
                height: 121,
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
                              (context, child, frame, wasSynchronouslyLoaded) {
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
            // Flexible bounds the inner column, which needs a finite height
            // because it pushes the price row to the bottom. Row 146.
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 14, 10, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (widget.showBrandLine)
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
                    AnimatedScale(
                      scale: _bumped ? 1.05 : 1,
                      duration: AppMotion.fast,
                      curve: AppMotion.press,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Expanded(child: PriceLine(product: product)),
                          Semantics(
                            button: true,
                            label: 'Add ${product.name} to cart',
                            child: PressScale(
                              onTap: _add,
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
