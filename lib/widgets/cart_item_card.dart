import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/cart_line.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency.dart';
import 'product_thumb.dart';
import 'qty_stepper.dart';

class CartItemCard extends StatelessWidget {
  const CartItemCard({
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    super.key,
  });

  final CartLine line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey<String>(line.signature),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: <Widget>[
            ProductThumb(
              icon: line.product.icon,
              tint: line.product.tint,
              imageAsset: line.product.imageAsset,
              label: line.product.name,
              size: 107,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    line.product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Catalog.categoryName(line.product.category).isEmpty
                        ? line.product.brand
                        : '${line.product.brand} · ${Catalog.categoryName(line.product.category)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.meta.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Text(
                        formatEgp(line.lineTotal),
                        style: AppTextStyles.price.copyWith(
                          fontSize: 13.5,
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      QtyStepper(
                        diameter: 36,
                        quantity: line.quantity,
                        compact: true,
                        onIncrement: onIncrement,
                        onDecrement: onDecrement,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
