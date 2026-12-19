import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';

import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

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
  final cart = ref.read(cartProvider);
  final outcome = cart.add(product, quantity: quantity, options: options);
  if (outcome == AddOutcome.added) {
    return true;
  }
  final current = cart.vendor;
  final startNew = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: OtlobDialog.shape,
      title: const Text('Start a new cart?', style: AppTextStyles.section),
      content: Text(
        'Your cart is from $current. Starting a new cart with '
        '${product.brand} will clear it.',
        style: AppTextStyles.bodyMuted,
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep my cart'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Start new cart'),
        ),
      ],
    ),
  );
  if (startNew != true) {
    return false;
  }
  cart.add(product, quantity: quantity, options: options, replaceVendor: true);
  return true;
}
