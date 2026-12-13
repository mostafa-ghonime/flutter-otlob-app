import 'package:flutter/material.dart';

import '../../app.dart';
import '../../models/order.dart';
import '../../motion/app_motion.dart';
import '../../routes.dart';
import '../../services/app_services.dart';
import '../../state/cart_model.dart';
import '../../utils/currency.dart';
import '../../widgets/cart_item_card.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/order_summary_card.dart';
import '../../widgets/page_title.dart';
import '../../widgets/primary_button.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context, CartModel cart) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Order? order = cart.placeOrder();
    if (order == null) {
      return;
    }
    // The order becomes a document on the account it belongs to. With no
    // account or no connection it still exists in this session, and the orders
    // screen says where the list came from.
    final String? uid = AppServices.auth?.user?.uid;
    if (AppServices.orders != null && uid != null) {
      try {
        await AppServices.orders!.save(uid, order);
      } catch (_) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Order kept on this device: it could not be saved to your account.'),
          ),
        );
      }
    }
    messenger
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
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              children: <Widget>[
          PageTitle(
            title: 'Your Cart',
            subtitle: '${cart.lineCount} items · ${formatEgp(cart.total)}',
          ),
          const SizedBox(height: 18),
          for (int i = 0; i < cart.lines.length; i++)
            FadeSlideIn(
              key: ValueKey<String>(cart.lines[i].product.id),
              delay: AppMotion.staggerAt(i),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: CartItemCard(
                  line: cart.lines[i],
                  onIncrement: () => cart.increment(cart.lines[i]),
                  onDecrement: () => cart.decrement(cart.lines[i]),
                  onRemove: () => cart.remove(cart.lines[i]),
                ),
              ),
            ),
          const SizedBox(height: 8),
          OrderSummaryCard(
            subtotal: cart.subtotal,
            deliveryFee: cart.deliveryTotal,
            total: cart.total,
          ),
              ],
            ),
          ),
          _CheckoutBar(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: PrimaryButton(
                label: 'Proceed to Checkout',
                trailingLabel: formatEgp(cart.total),
                onPressed: () => _checkout(context, cart),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The pinned checkout bar: it rises the frame's twelve pixels and fades in
/// when the cart first has something to check out, and it sits still after.
class _CheckoutBar extends StatefulWidget {
  const _CheckoutBar({required this.child});

  final Widget child;

  @override
  State<_CheckoutBar> createState() => _CheckoutBarState();
}

class _CheckoutBarState extends State<_CheckoutBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return widget.child;
    }
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.enter,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (BuildContext context, Widget? child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - curved.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
