import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/cart_line.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/product_thumb.dart';
import 'package:otlob_app/widgets/qty_stepper.dart';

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
          borderRadius: BorderRadius.circular(OtlobRadius.field),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.ink),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.field),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: <Widget>[
            ProductThumb(
              icon: line.product.icon,
              tint: line.product.tint,
              imageAsset: line.product.imageAsset,
              size: 107,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    line.product.name,
                    // Two lines, not one: in a food app the name is the thing
                    // people check before they pay for it.
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    // The dish's own brand and category, as the shop names
                    // them: nothing is looked up in a bundled list, so a
                    // category the app has never seen still prints.
                    line.product.category.isEmpty
                        ? line.product.brand
                        : '${line.product.brand} · ${_titleCase(line.product.category)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.meta.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      // Expanded, not Flexible with a Spacer beside it: the
                      // two shared the free space and the price was cut to
                      // "240 E..." while there was room on the row for it.
                      Expanded(
                        child: Text(
                          formatEgp(line.lineTotal),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.price.copyWith(
                            fontSize: 13.5,
                            color: AppColors.primaryStrong,
                          ),
                        ),
                      ),
                      QtyStepper(
                        diameter: 36,
                        quantity: line.quantity,
                        compact: true,
                        onIncrement: onIncrement,
                        // At one, the minus is the way out of the cart: the
                        // same removal the swipe makes, with the same undo.
                        onDecrement: line.quantity > 1 ? onDecrement : onRemove,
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

/// The shop sends a category's name, and the app's own model keeps it folded
/// to lower case for matching. This is the one place it is drawn, so the first
/// letter is restored rather than the name being replaced by a lookup.
String _titleCase(String value) =>
    value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
