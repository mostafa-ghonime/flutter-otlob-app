import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';


import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/design_system/components/glass.dart';
import 'package:otlob_app/design_system/components/start_new_cart_dialog.dart';
import 'package:otlob_app/models/basket_models.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';

/// Adding something to the cart, including the one case that needs a decision.
///
/// The cart belongs to one store. When a person adds something from a second
/// store, the app asks before it throws the first one away, and says why: one
/// order comes from one store, which is what makes the delivery fee and the
/// receipt true. Every screen adds through here, so no screen can invent its
/// own version of that rule.
Future<bool> addProductToCart(
  BuildContext context,
  WidgetRef ref,
  Product product, {
  int quantity = 1,
  List<ProductOption> options = const <ProductOption>[],
}) async {
  // With a shop session the shop holds the cart, and the cart screen shows the
  // shop's basket. An add that only reached the local cart would vanish the
  // moment the person opened it, so the add goes to the shop and the local
  // cart is not used at all.
  final shopProduct = int.tryParse(product.id);
  if (ref.read(apiSessionProvider) != null && shopProduct != null) {
    final api = ref.read(storeApiProvider);
    final basket =
        ref.read(basketProvider).asData?.value ?? CustomerBasket.empty;
    final already = basket.lines
        .where((line) => line.productId == shopProduct)
        .fold<int>(0, (sum, line) => sum + line.quantity);
    try {
      await api.addToBasket(productId: shopProduct, quantity: already + quantity);
      ref.invalidate(basketProvider);
      return true;
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          OtlobSnack.message(errorSentence(error, subject: 'the basket')),
        );
      }
      return false;
    }
  }
  final cart = ref.read(cartProvider);
  final outcome = cart.add(product, quantity: quantity, options: options);
  if (outcome == AddOutcome.added) {
    return true;
  }
  final current = cart.vendor;
  final startNew = await showDialog<bool>(
    context: context,
    barrierColor: appBarrier,
    builder: (context) => startNewCartDialog(
      currentVendor: current ?? 'another restaurant',
      newBrand: product.brand,
      onStartNew: () => Navigator.of(context).pop(true),
      onKeep: () => Navigator.of(context).pop(false),
    ),
  );
  if (startNew != true) {
    return false;
  }
  cart.add(product, quantity: quantity, options: options, replaceVendor: true);
  return true;
}
