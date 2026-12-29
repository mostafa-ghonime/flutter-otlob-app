import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/models/cart_line.dart';
import 'package:otlob_app/models/saved_address.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/motion/haptics.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/cart/finish_in_shop_dialog.dart';
import 'package:otlob_app/screens/cart/server_cart.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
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
import 'package:otlob_app/widgets/shop_session_notice.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  /// Set when a signed-in order could not be written to the account. The
  /// person stays on the cart, with the cart intact, and the message sits
  /// above the button they just pressed.
  String? _failure;

  Future<void> _checkout(BuildContext context, CartModel cart) async {
    // Nothing in the shipping app writes an order anywhere but the shop. A
    // person signed in with GitHub gets one sentence here, at the order they
    // are already placing, and their cart is carried across by the sign-in.
    if (ref.read(apiSessionProvider) == null) {
      await finishInShop(context, ref);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    // No minimum is applied here. The shop does not send one, and the number
    // this used to read was the app's own bundled figure: a rule nobody at the
    // shop wrote, stopping a checkout the shop would have taken.
    final gateway = ref.watch(ordersProvider);
    final uid = ref.watch(authProvider)?.user?.uid;
    // The order carries the address it is going to, taken at the moment it is
    // placed: a receipt that does not say where the food goes is half a
    // receipt. A device with no saved address still places the order, and the
    // receipt simply has no address to print.
    SavedAddress? address;
    final profile = ref.read(profileProvider);
    if (profile != null) {
      try {
        final addresses = await profile.loadAddresses(uid ?? 'local');
        if (addresses.isNotEmpty) {
          address = addresses.firstWhere(
            (saved) => saved.isDefault,
            orElse: () => addresses.first,
          );
        }
      } on Object catch (_) {
        address = null;
      }
    }
    if (!context.mounted) {
      return;
    }
    // The cart as it stands, so a refused write can put it back exactly.
    final snapshot = List<CartLine>.of(cart.lines);
    final placed = cart.placeOrder(address: address);
    if (placed == null) {
      return;
    }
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
        // The write was refused, so no order exists anywhere but in memory.
        // The cart comes back, the confirmation screen is not shown at all,
        // and the person is told the truth where they are standing.
        cart.restoreAll(snapshot);
        if (mounted) {
          setState(() {
            _failure =
                'Your order could not be confirmed, so nothing was charged. '
                'Your cart is still here - try again when you are ready.';
          });
        }
        return;
      }
    }
    Haptics.placed();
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
  Widget build(BuildContext context) {
    // Once the shop holds the cart, the shop's basket is the cart. The local
    // cart is only the cart before that, and what it holds is carried into the
    // basket at the sign-in rather than being shown beside it.
    if (ref.watch(apiSessionProvider) != null) {
      return const ServerCart();
    }
    final cart = ref.watch(cartProvider);

    if (cart.isEmpty) {
      // A cart that emptied because the session ended is not the same as one
      // nobody filled, so the notice sits above the empty scene.
      final Widget scene = CartEmptyScene(
        onBrowse: () => context.go(AppRoutes.explore),
      );
      if (!ref.watch(shopSessionLostProvider)) {
        return SafeArea(bottom: false, child: scene);
      }
      return SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: ShopSessionNotice(
                onSignIn: () => context.go(AppRoutes.login),
              ),
            ),
            Expanded(child: scene),
          ],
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
                if (ref.watch(shopSessionLostProvider))
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: ShopSessionNotice(
                      onSignIn: () => context.go(AppRoutes.login),
                    ),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Said where the button is, and said before the tap: a
                  // button that answers a press with a toast at the bottom of
                  // the screen is a button that looks broken.
                  if (_failure != null) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _failure!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                  // No minimum here. The shop sets none, and the number this
                  // used to enforce came from the bundled catalogue - a rule
                  // nobody asked for, in front of a button that only opens the
                  // shop sign-in. What the shop does not ask for, the app does
                  // not invent.
                  PrimaryButton(
                    label: 'Place order',
                    trailingLabel: formatEgp(cart.total),
                    onPressed: () => _checkout(context, cart),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
