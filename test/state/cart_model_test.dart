import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/state/cart_model.dart';

void main() {
  group('CartModel', () {
    test('starts with the two lines drawn in the design', () {
      final CartModel cart = CartModel();

      expect(cart.lineCount, 2);
      expect(cart.itemCount, 3);
      expect(cart.subtotal, 640);
      expect(cart.deliveryTotal, 25);
      expect(cart.total, 665);
    });

    test('an empty cart has no delivery fee', () {
      final CartModel cart = CartModel(seeded: false);

      expect(cart.isEmpty, isTrue);
      expect(cart.itemCount, 0);
      expect(cart.subtotal, 0);
      expect(cart.deliveryTotal, 0);
      expect(cart.total, 0);
    });

    test('adding the same product and options merges into one line', () {
      final CartModel cart = CartModel(seeded: false);
      final Product product = Catalog.productById('glazed-donuts');

      cart.add(product);
      cart.add(product);

      expect(cart.lineCount, 1);
      expect(cart.itemCount, 2);
      expect(cart.subtotal, 360);
    });

    test('the same product with different options is a separate line', () {
      final CartModel cart = CartModel(seeded: false);
      final Product product = Catalog.productById('double-truffle-burger');
      const ProductOption spicy = ProductOption(id: 'spicy', label: 'Spicy', extraPrice: 5);
      const ProductOption mild = ProductOption(id: 'mild', label: 'Mild');

      cart.add(product, options: <ProductOption>[mild]);
      cart.add(product, options: <ProductOption>[spicy]);

      expect(cart.lineCount, 2);
      expect(cart.subtotal, 180 + 185);
      expect(cart.lines.last.unitPrice, 185);
    });

    test('decrementing the last unit removes the line', () {
      final CartModel cart = CartModel(seeded: false);
      cart.add(Catalog.productById('glazed-donuts'));

      cart.decrement(cart.lines.first);

      expect(cart.isEmpty, isTrue);
      expect(cart.lines, isEmpty);
    });

    test('placing an order empties the cart and records the order', () {
      final CartModel cart = CartModel();

      final order = cart.placeOrder();

      expect(order, isNotNull);
      expect(order!.total, 665);
      expect(order.itemCount, 3);
      expect(cart.isEmpty, isTrue);
      expect(cart.placedOrders, hasLength(1));
      expect(cart.placeOrder(), isNull);
    });

    test('notifies listeners when it changes', () {
      final CartModel cart = CartModel(seeded: false);
      int notifications = 0;
      cart.addListener(() => notifications++);

      cart.add(Catalog.productById('glazed-donuts'));
      cart.increment(cart.lines.first);
      cart.clear();

      expect(notifications, 3);
    });
  });
}
