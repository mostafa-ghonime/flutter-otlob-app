// The catalog is the app's only data source, so what can go wrong is a menu
// that lists another kitchen's dish, a dish with no photograph, a cuisine chip
// that opens nothing, or a delivery fee with a second copy somewhere. Each is
// proved here rather than found on screen.
import 'package:flutter_test/flutter_test.dart';

import 'package:otlob_app/data/catalog.dart';

void main() {
  test(
    'every restaurant has a menu of its own, and every dish has a photo',
    () {
      for (final restaurant in Catalog.restaurants) {
        final menu = Catalog.menuFor(restaurant.id);
        expect(menu, isNotEmpty, reason: '${restaurant.name} has no dishes');
        for (final dish in menu) {
          expect(
            dish.imageAsset,
            isNotNull,
            reason: '${dish.name} is listed without a photograph',
          );
          expect(
            dish.brand,
            restaurant.name,
            reason:
                '${dish.name} is on ${restaurant.name} but belongs elsewhere',
          );
        }
      }
    },
  );

  test('the menus do not borrow each other\'s dishes', () {
    final seen = <String, String>{};
    for (final restaurant in Catalog.restaurants) {
      for (final dish in Catalog.menuFor(restaurant.id)) {
        final owner = seen[dish.id];
        expect(
          owner == null || owner == restaurant.name,
          isTrue,
          reason: '${dish.id} is on $owner and ${restaurant.name}',
        );
        seen[dish.id] = restaurant.name;
      }
    }
  });

  test('Luigi\'s four dishes are the four, at the counter prices', () {
    final menu = Catalog.menuFor('luigis-oven');
    expect(menu.map((dish) => dish.name).toList(), <String>[
      'Margherita Pizza',
      'Pepperoni Pizza',
      'Spaghetti Pomodoro',
      'Tiramisu',
    ]);
    expect(menu.map((dish) => dish.price).toList(), <num>[140, 165, 130, 70]);
  });

  test('every cuisine chip opens at least one kitchen', () {
    expect(Catalog.cuisines.map((c) => c.name).toList(), <String>[
      'Burgers',
      'Pizza',
      'Sushi',
      'Salads',
      'Desserts',
    ]);
    for (final cuisine in Catalog.cuisines) {
      expect(
        Catalog.restaurantsForCuisine(cuisine.id),
        isNotEmpty,
        reason: '${cuisine.name} opens an empty list',
      );
    }
    // Coffee is not a cuisine here: no restaurant serves it.
    expect(Catalog.cuisines.map((c) => c.id), isNot(contains('coffee')));
  });

  test('one delivery fee source, and it agrees with every restaurant', () {
    for (final restaurant in Catalog.restaurants) {
      expect(
        Catalog.deliveryFeeFor(restaurant.name),
        restaurant.deliveryFee,
        reason: '${restaurant.name} is quoted two fees',
      );
    }
    expect(Catalog.deliveryFeeFor(null), Catalog.standardDeliveryFee);
    expect(Catalog.deliveryFeeFor('A brand with no page'), 25);
  });

  test('a dish that only a menu carries still opens its own page', () {
    expect(Catalog.maybeProductById('tiramisu')?.name, 'Tiramisu');
    expect(Catalog.maybeProductById('tbs-chocolate-cake')?.price, 150);
    expect(Catalog.maybeProductById('no-such-dish'), isNull);
  });
}
