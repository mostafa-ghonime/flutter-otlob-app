import 'package:flutter_riverpod/legacy.dart';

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
final ChangeNotifierProvider<CartModel> cartProvider =
    ChangeNotifierProvider<CartModel>((ref) {
      return CartModel();
    });
