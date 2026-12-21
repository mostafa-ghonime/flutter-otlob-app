import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/models/cart_line.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/motion/haptics.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/cart_item_card.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/lift_fade_in.dart';
import 'package:otlob_app/widgets/order_summary_card.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/primary_button.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Future<void> _checkout(
    BuildContext context,
    WidgetRef ref,
    CartModel cart,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    // The order becomes a document on the account it belongs to. With no
    // account or no connection it still exists in this session, and the orders
    // screen says where the list came from.
    final uid = ref.watch(authProvider)?.user?.uid;
    int? number;
    if (ref.watch(ordersProvider) != null && uid != null) {
      try {
        number = await ref.watch(ordersProvider)!.nextNumber(uid);
      } on Object catch (_) {
        // Offline, or the account cannot be read: the session counts instead.
      }
    }
    final order = cart.placeOrder(number: number);
    if (order == null) {
      return;
    }
    Haptics.placed();
    if (ref.watch(ordersProvider) != null && uid != null) {
      try {
        await ref.watch(ordersProvider)!.save(uid, order);
      } on Object catch (_) {
        messenger.showSnackBar(
          OtlobSnack.message(
            'Order kept on this device: it could not be saved to your account.',
          ),
        );
      }
    }
    messenger.hideCurrentSnackBar();
    if (!context.mounted) {
      return;
    }
    unawaited(context.push(AppRoutes.confirmation, extra: order));
  }

  /// Removing a line is the one destructive thing on this screen, so it can be
  /// taken back: the line returns to the place it was in, not to the end.
  void _remove(BuildContext context, CartModel cart, CartLine line) {
    final index = cart.lines.indexOf(line);
    cart.remove(line);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        OtlobSnack.withAction(
          text: '${line.product.name} removed',
          actionLabel: 'Undo',
          onAction: () => cart.restore(line, index),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    if (cart.isEmpty) {
      return SafeArea(
        bottom: false,
        child: EmptyState(
          title: 'Your cart is empty',
          message:
              'Add something from a brand or a restaurant and it will show up here.',
          actionLabel: 'Start an order',
          onAction: () => context.go(AppRoutes.explore),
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
                  subtitle:
                      '${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'} · ${formatEgp(cart.total)}',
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
                        onRemove: () => _remove(context, cart, cart.lines[i]),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                OrderSummaryCard(
                  // The cart carries the kitchen it came from: an order belongs
                  // to one restaurant, and the summary says which.
                  title: cart.vendor == null
                      ? 'Order summary'
                      : 'From ${cart.vendor}',
                  subtotal: cart.subtotal,
                  deliveryFee: cart.deliveryTotal,
                  total: cart.total,
                ),
              ],
            ),
          ),
          LiftFadeIn(
            child: Padding(
              // The capsule floats over the page, so the action has to clear
              // it: without this the button sat behind the glass and a tap on
              // it landed on the bar instead.
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                12 + AppBottomNav.clearance,
              ),
              child: PrimaryButton(
                label: 'Place order',
                trailingLabel: formatEgp(cart.total),
                onPressed: () => _checkout(context, ref, cart),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
