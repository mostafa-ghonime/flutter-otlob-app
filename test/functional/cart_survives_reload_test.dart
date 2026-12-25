import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';

/// The cart belongs to the person until they empty it or place it.
///
/// It used to live only in memory, so a reload - a call, a notification, a
/// browser tab closed and reopened - emptied the basket with nothing said. It
/// is written to the device on every change and read back at launch now, and
/// this walks that: fill a cart, throw the container away the way a reload
/// does, and open a new one.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Product product() {
    final found = Catalog.maybeProductById(Catalog.products.first.id);
    expect(found, isNotNull);
    return found!;
  }

  testWidgets('a cart filled before a reload is still there after it',
      (tester) async {
    final item = product();

    final first = ProviderContainer();
    addTearDown(first.dispose);
    await tester.runAsync(() async {
      first.read(cartProvider).add(item, quantity: 3);
      // The write is asynchronous; give it the turn it needs.
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    expect(first.read(cartProvider).itemCount, 3);

    // A reload: the container and everything in it is gone.
    first.dispose();

    final second = ProviderContainer();
    addTearDown(second.dispose);
    await tester.runAsync(() async {
      second.read(cartProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    final cart = second.read(cartProvider);
    expect(cart.lineCount, 1);
    expect(cart.itemCount, 3);
    expect(cart.lines.first.product.id, item.id);
    expect(cart.lines.first.product.name, item.name);
    expect(cart.lines.first.unitPrice, item.price);
  });

  testWidgets('a shop item, which the bundled catalogue does not hold, comes '
      'back by the fields written down', (tester) async {
    // An item from the shop's own catalogue: a number for an id, a picture at
    // a URL, and no entry in the bundled catalogue to look it up in.
    final item = Product(
      id: '9',
      name: 'Blueberry Cheesecake',
      brand: 'Starbucks',
      category: 'Cake',
      price: 15,
      description: 'A slice.',
      icon: Catalog.products.first.icon,
      tint: 0xFFEEDDBB,
      pictureUrl: 'https://example.test/cake.jpg',
    );

    final first = ProviderContainer();
    addTearDown(first.dispose);
    await tester.runAsync(() async {
      first.read(cartProvider).add(item, quantity: 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    first.dispose();

    final second = ProviderContainer();
    addTearDown(second.dispose);
    await tester.runAsync(() async {
      second.read(cartProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    final line = second.read(cartProvider).lines.single;
    expect(line.product.id, '9');
    expect(line.product.name, 'Blueberry Cheesecake');
    expect(line.product.brand, 'Starbucks');
    expect(line.quantity, 2);
    expect(line.unitPrice, 15);
  });

  testWidgets('an emptied cart stays empty across a reload', (tester) async {
    final item = product();
    final first = ProviderContainer();
    addTearDown(first.dispose);
    await tester.runAsync(() async {
      first.read(cartProvider).add(item);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      first.read(cartProvider).clear();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    first.dispose();

    final second = ProviderContainer();
    addTearDown(second.dispose);
    await tester.runAsync(() async {
      second.read(cartProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    expect(second.read(cartProvider).isEmpty, isTrue);
  });
}
