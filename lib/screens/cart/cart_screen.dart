import 'package:flutter/material.dart';

import '../../app.dart';
import '../../models/cart_line.dart';
import '../../models/order.dart';
import '../../routes.dart';
import '../../state/cart_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/currency.dart';
import '../../widgets/cart_item_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/order_summary_card.dart';
import '../../widgets/page_title.dart';
import '../../widgets/primary_button.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _checkout(BuildContext context, CartModel cart) {
    final Order? order = cart.placeOrder();
    if (order == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Order ${order.number} placed. Track it in Orders.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final CartModel cart = CartScope.of(context);

    if (cart.isEmpty) {
      return SafeArea(
        bottom: false,
        child: EmptyState(
          icon: Icons.shopping_bag_outlined,
          title: 'Your cart is empty',
          message: 'Add something from a brand or a restaurant and it will show up here.',
          actionLabel: 'Start an order',
          onAction: () => Navigator.of(context).pushReplacementNamed(AppRoutes.explore),
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        children: <Widget>[
          PageTitle(
            title: 'Your Cart',
            subtitle: '${cart.itemCount} items · ${formatEgp(cart.total)}',
          ),
          const SizedBox(height: 18),
          for (final CartLine line in cart.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CartItemCard(
                line: line,
                onIncrement: () => cart.increment(line),
                onDecrement: () => cart.decrement(line),
                onRemove: () => cart.remove(line),
              ),
            ),
          const SizedBox(height: 8),
          OrderSummaryCard(
            subtotal: cart.subtotal,
            deliveryFee: cart.deliveryTotal,
            total: cart.total,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Proceed to Checkout',
            trailingLabel: formatEgp(cart.total),
            onPressed: () => _checkout(context, cart),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              const Icon(Icons.info_outline_rounded, size: 15, color: AppColors.muted),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Swipe a line to the left to remove it.',
                  style: AppTextStyles.meta.copyWith(fontSize: 11.5),
                ),
              ),
              TextButton(
                onPressed: cart.clear,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.muted,
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text('Clear cart', style: AppTextStyles.meta.copyWith(fontSize: 11.5)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
