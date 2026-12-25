import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/state/home_popular.dart';

Order _order(String vendor, DateTime at, List<String> photos) => Order(
  number: '1',
  placedAt: at,
  status: OrderStatus.delivered,
  itemCount: photos.length,
  deliveryType: 'Delivery',
  total: 100,
  photos: photos,
  vendor: vendor,
);

void main() {
  const latte = 'assets/imagery/products/treated/vanilla-latte.jpg';
  const cookie = 'assets/imagery/products/treated/chocolate-chip-cookie.jpg';
  const mocha = 'assets/imagery/products/treated/dark-chocolate-mocha.jpg';

  final morning = DateTime(2026, 12, 18, 7, 20);
  final evening = DateTime(2026, 12, 18, 21, 20);

  // Four mornings of latte, three evenings of cookie, one lunchtime of mocha.
  final history = <Order>[
    for (final day in <int>[18, 17, 16, 15])
      _order('Costa', DateTime(2026, 12, day, 8), <String>[latte]),
    for (final day in <int>[18, 17, 16])
      _order('Cilantro', DateTime(2026, 12, day, 21), <String>[cookie]),
    _order('Costa', DateTime(2026, 12, 15, 13), <String>[mocha]),
  ];

  test('the morning grid opens on what the mornings carry', () {
    final ranked = rankForDayPart(history, now: morning, menu: Catalog.products);
    expect(ranked.first.id, 'vanilla-latte');
  });

  test('the evening grid opens on what the evenings carry', () {
    final ranked = rankForDayPart(history, now: evening, menu: Catalog.products);
    expect(ranked.first.id, 'chocolate-chip-cookie'); // the cookie's id
  });

  test('the same history ranks two different grids at two hours', () {
    final am = rankForDayPart(history, now: morning, menu: Catalog.products)
        .map((p) => p.id)
        .toList();
    final pm = rankForDayPart(history, now: evening, menu: Catalog.products)
        .map((p) => p.id)
        .toList();
    expect(am, isNot(equals(pm)));
  });

  test('with no history the menu keeps its own order', () {
    final ranked = rankForDayPart(
      const <Order>[],
      now: morning,
      menu: Catalog.products,
    );
    final photographed = Catalog.products.where((p) => p.imageAsset != null);
    expect(
      ranked.take(photographed.length).map((p) => p.id),
      equals(photographed.map((p) => p.id)),
    );
  });

  test('with no menu there is nothing to rank, and the grid is empty', () {
    // The grid used to fall back to the app's bundled catalogue here, which put
    // dishes the shop does not serve under a heading about the shop's menu.
    final ranked = rankForDayPart(const <Order>[], now: morning);
    expect(ranked, isEmpty);
  });

  test('a dish with a photograph still comes before one without', () {
    // Every dish in the catalogue now has a photograph, so the rule is proved
    // on a menu that carries one without: a dish the design never photographed
    // still sorts after every dish it did.
    const bare = Product(
      id: 'bare',
      name: 'No Picture',
      brand: 'Costa',
      category: 'latte',
      price: 100,
      description: 'A dish with no photograph.',
      icon: Icons.coffee_rounded,
      tint: 0,
    );
    final ranked = rankForDayPart(
      history,
      now: morning,
      menu: <Product>[...Catalog.products, bare],
    );
    final lastPhotographed = ranked.lastIndexWhere((p) => p.imageAsset != null);
    final firstBare = ranked.indexWhere((p) => p.imageAsset == null);
    expect(firstBare, ranked.length - 1);
    expect(lastPhotographed, lessThan(firstBare));
  });
}
