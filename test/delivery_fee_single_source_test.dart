import 'package:flutter_test/flutter_test.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/state/cart_model.dart';

/// The cart quotes one fee and the restaurant page quotes one fee. They are the
/// same number only because both read the same restaurant. A brand string that
/// no restaurant answers to used to fall through to the standard fee in
/// silence, which is how a page that said Free could be charged 25 EGP.
void main() {
  test('a brand resolves to its restaurant by name', () {
    expect(Catalog.restaurantNamed('Burger House')?.id, 'burger-house');
    expect(Catalog.restaurantNamed("Luigi's Oven")?.id, 'luigis-oven');
    expect(Catalog.restaurantNamed('Sakura House')?.id, 'sakura-house');
  });

  test('punctuation and case cannot move the fee', () {
    // The brand and the restaurant name are written by different people on
    // different days. One apostrophe must not turn a free delivery into 25.
    for (final variant in <String>[
      "Luigi's Oven",
      'Luigis Oven',
      "luigi's oven",
      'LUIGIS OVEN',
    ]) {
      expect(Catalog.deliveryFeeFor(variant), 0, reason: variant);
    }
  });

  test('the cart charges no delivery fee until the shop sends one', () {
    // The shop sends its own delivery methods and the person picks one at the
    // checkout, so a cart has no delivery cost before that. It used to add the
    // bundled restaurant's fee - 25, a number no shop method charges - and the
    // cart header, the bar and the summary were all built on it.
    for (final restaurant in Catalog.restaurants) {
      final dish = Catalog.menuFor(restaurant.id).firstWhere(
        (product) => Catalog.restaurantNamed(product.brand)?.id == restaurant.id,
        orElse: () => throw StateError('no dish for ${restaurant.name}'),
      );
      final cart = CartModel()..add(dish);
      expect(cart.deliveryTotal, 0, reason: restaurant.name);
      expect(cart.total, cart.subtotal, reason: restaurant.name);
    }
  });

  test('every orderable brand either has a restaurant or is declared brand-only', () {
    // A brand with no restaurant has no page that can quote its fee, so the
    // cart would charge a number no screen ever showed. This list is the
    // gap that has to be closed before those brands can be ordered from a
    // page of their own; the test keeps it visible instead of silent.
    const brandOnly = <String>{'Starbucks', 'Costa', 'Cilantro', 'On The Run'};
    final every = <Product>[
      ...Catalog.products,
      for (final restaurant in Catalog.restaurants) ...Catalog.menuFor(restaurant.id),
    ];
    for (final product in every) {
      final resolved = Catalog.restaurantNamed(product.brand) != null;
      expect(
        resolved || brandOnly.contains(product.brand),
        isTrue,
        reason: '${product.brand} has no restaurant and is not declared brand-only',
      );
    }
  });
}
