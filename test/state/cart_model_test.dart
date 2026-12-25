import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/state/cart_model.dart';

import '../support/harness.dart';

void main() {
  group('CartModel', () {
    test('starts empty, because a cart belongs to the person filling it', () {
      final cart = CartModel();

      expect(cart.isEmpty, isTrue);
      expect(cart.lineCount, 0);
    });

    test('the two lines the design draws add up the way the design does', () {
      final cart = designCart();

      expect(cart.lineCount, 2);
      expect(cart.itemCount, 4);
      expect(cart.subtotal, 880);
      // No delivery fee is added before the shop sends one: the 25 was the
      // app's own number and no shop method charges it.
      expect(cart.deliveryTotal, 0);
      expect(cart.total, 880);
      expect(cart.vendor, 'Starbucks');
    });

    test('a cart belongs to one store, and a second store asks first', () {
      final cart = CartModel()
        ..add(Catalog.productById('double-caramel-frappuccino'));

      expect(cart.vendor, 'Starbucks');

      // Costa is a different store: the add is refused, and the cart is intact.
      final outcome = cart.add(Catalog.productById('vanilla-latte'));
      expect(outcome, AddOutcome.otherVendor);
      expect(cart.lineCount, 1);
      expect(cart.vendor, 'Starbucks');

      // The person said yes to starting over: the old store goes, the new one
      // arrives, and there is still exactly one vendor and one delivery fee.
      final replaced = cart.add(
        Catalog.productById('vanilla-latte'),
        replaceVendor: true,
      );
      expect(replaced, AddOutcome.added);
      expect(cart.vendor, 'Costa');
      expect(cart.lineCount, 1);
      expect(cart.deliveryTotal, 0);
    });

    test('an empty cart has no delivery fee', () {
      final cart = CartModel();

      expect(cart.isEmpty, isTrue);
      expect(cart.itemCount, 0);
      expect(cart.subtotal, 0);
      expect(cart.deliveryTotal, 0);
      expect(cart.total, 0);
    });

    test('adding the same product and options merges into one line', () {
      final cart = CartModel();
      final product = Catalog.productById('glazed-donuts');

      cart
        ..add(product)
        ..add(product);

      expect(cart.lineCount, 1);
      expect(cart.itemCount, 2);
      expect(cart.subtotal, 360);
    });

    test('the same product with different options is a separate line', () {
      final cart = CartModel();
      final product = Catalog.productById('double-truffle-smash-burger');
      const spicy = ProductOption(id: 'spicy', label: 'Spicy', extraPrice: 5);
      const mild = ProductOption(id: 'mild', label: 'Mild');

      cart
        ..add(product, options: <ProductOption>[mild])
        ..add(product, options: <ProductOption>[spicy]);

      expect(cart.lineCount, 2);
      expect(cart.subtotal, 180 + 185);
      expect(cart.lines.last.unitPrice, 185);
    });

    test('decrementing the last unit removes the line', () {
      final cart = CartModel()..add(Catalog.productById('glazed-donuts'));

      cart.decrement(cart.lines.first);

      expect(cart.isEmpty, isTrue);
      expect(cart.lines, isEmpty);
    });

    test('placing an order empties the cart and records the order', () {
      final cart = designCart();

      final order = cart.placeOrder();

      expect(order, isNotNull);
      // The order carries what the cart's lines come to; the delivery cost is
      // the shop's and is added at the checkout.
      expect(order!.total, 880);
      expect(order.itemCount, 4);
      expect(order.vendor, 'Starbucks');
      expect(cart.isEmpty, isTrue);
      expect(cart.placedOrders, hasLength(1));
      expect(cart.placeOrder(), isNull);
    });

    test('notifies listeners when it changes', () {
      final cart = CartModel();
      var notifications = 0;
      cart.addListener(() => notifications++);

      cart
        ..add(Catalog.productById('glazed-donuts'))
        ..increment(cart.lines.first)
        ..clear();

      expect(notifications, 3);
    });
  });
}
