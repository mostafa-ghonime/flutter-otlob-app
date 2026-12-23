import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/models/cart_line.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/motion/haptics.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/cart_empty_scene.dart';
import 'package:otlob_app/widgets/cart_item_card.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/lift_fade_in.dart';
import 'package:otlob_app/widgets/order_summary_card.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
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
    final gateway = ref.watch(ordersProvider);
    final uid = ref.watch(authProvider)?.user?.uid;
    final placed = cart.placeOrder();
    if (placed == null) {
      return;
    }
    Haptics.placed();
    // The shop issues the number, and it issues it as it writes the order, so
    // the number the receipt shows is the number on the account. With no
    // account or no connection the order stays on this device under a number
    // this session made up, and the orders screen says where the list came
    // from.
    var order = placed;
    if (gateway != null && uid != null) {
      try {
        final number = await gateway.place(uid, placed);
        order = cart.renumber(placed, number) ?? placed.withNumber(number);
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
        child: CartEmptyScene(
          onBrowse: () => context.go(AppRoutes.explore),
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
              padding: const EdgeInsets.fromLTRB(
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
