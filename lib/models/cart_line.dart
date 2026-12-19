import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/product.dart';

/// A product plus the choices and quantity the customer picked.
class CartLine {
  const CartLine({
    required this.product,
    required this.quantity,
    this.options = const <ProductOption>[],
  });

  final Product product;
  final int quantity;
  final List<ProductOption> options;

  num get unitPrice =>
      product.price + options.fold<num>(0, (sum, o) => sum + o.extraPrice);

  num get lineTotal => unitPrice * quantity;

  /// Two lines with the same product and the same choices are the same line.
  String get signature {
    final ids = options.map((o) => o.id).toList()..sort();
    return '${product.id}|${ids.join(',')}';
  }

  String get optionsLabel => options.map((o) => o.label).join(' · ');

  CartLine copyWith({int? quantity}) {
    return CartLine(
      product: product,
      quantity: quantity ?? this.quantity,
      options: options,
    );
  }
}
