import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';

import 'package:otlob_app/services/cart_store.dart';
import 'package:otlob_app/state/cart_model.dart';

/// The one cart, owned by the container instead of handed down the tree.
///
/// Home, the product page, the restaurant page and the cart screen all read
/// this provider, so the badge and the totals cannot drift apart. A test
/// overrides it with the cart it wants to assert on.
///
/// [CartModel] is a ChangeNotifier, so the container listens to it and every
/// reader rebuilds on a change. When the cart becomes immutable state with its
/// own notifier at the style gate, this line becomes a NotifierProvider and the
/// screens keep reading `ref.watch(cartProvider)` exactly as they do now.
/// The cart lives on the device until it is placed: it is read back at launch
/// and written on every change, so a reload does not empty it. The shop hears
/// about it once, at the shop sign-in, when the lines are replayed into the
/// shop's basket (see ShopIdentity).
final ChangeNotifierProvider<CartModel> cartProvider =
    ChangeNotifierProvider<CartModel>((ref) {
      final cart = CartModel();
      unawaited(CartStore.read().then(cart.hydrate));
      void save() {
        unawaited(CartStore.write(cart.lines));
      }

      cart.addListener(save);
      return cart;
    });
