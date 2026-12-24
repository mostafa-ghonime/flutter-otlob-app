import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/photo_hero.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/product_thumb.dart';

/// One dish on the restaurant's menu: picture, name, price, and the button
/// that puts it in the cart.
///
/// Two targets, not one. The row opens the dish's own page, where its options
/// and its photograph live; the button beside it adds the dish in place,
/// without taking the person off the menu they are reading.
class MenuRow extends StatelessWidget {
  const MenuRow({
    required this.product,
    required this.quantity,
    required this.onAdd,
    required this.onOpen,
    super.key,
  });

  final Product product;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    // The same family as the grid card, laid on its side: the same paper to
    // white surface, the same three shadows, the same corner and the same
    // coral add button. A dish cannot be one object on the menu and another in
    // the grid a screen away.
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[AppColors.surface, AppColors.surfaceAlt],
        ),
        borderRadius: BorderRadius.circular(OtlobRadius.xl),
        border: Border.all(color: AppColors.line.withValues(alpha: 0.85)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.03),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              button: true,
              label: 'Open ${product.name}',
              child: FocusRing(
                onTap: onOpen,
                child: Row(
                  children: <Widget>[
                    // The dish's own photograph, and the same designed absence
                    // when it has none: the menu is where a person decides what
                    // to eat, so the food is shown there and not only on the
                    // dish's own page.
                    // The dish's photograph is the object that flies to its
                    // page: the row and the header carry the same tag, so the
                    // picture travels instead of being replaced.
                    PhotoHero(
                      tag: 'product-image-${product.id}',
                      radius: 14,
                      child: ProductThumb(
                        icon: product.icon,
                        tint: product.tint,
                        imageAsset: product.imageAsset,
                        size: 56,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitle.copyWith(
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            product.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.meta.copyWith(fontSize: 11),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            formatEgp(product.price),
                            style: AppTextStyles.price.copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Air between the words and the add button: the description is one
          // ellipsised line, and without this it stops dead against the coral
          // circle and reads as text running under it.
          const SizedBox(width: 12),
          Semantics(
            button: true,
            label: 'Add ${product.name}',
            child: FocusRing(
              onTap: onAdd,
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  quantity > 0 ? Icons.check_rounded : Icons.add_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
