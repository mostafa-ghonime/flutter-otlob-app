import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/day_part.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/catalog_providers.dart';

/// The grid under "Popular this morning" is drawn from here.
///
/// The heading names a part of the day, so the list under it has to be about
/// that part: the dishes the history actually carries in the mornings, then
/// the rest of the menu. Without this the heading was a claim the grid did not
/// keep - the same dish under "Popular this morning" and "Popular tonight" -
/// and a heading that lies is worse than a heading that says nothing.
///
/// The ranking counts an order's own photographs, because that is how an order
/// records what was in it: an order carries the photographs of the dishes it
/// bought, and a dish is the product with that photograph. Nothing is invented
/// to break a tie; dishes nobody has ordered in this part keep the menu's own
/// order, which is the order the catalogue was written in.
List<Product> rankForDayPart(
  List<Order> history, {
  required DateTime now,
  List<Product> menu = const <Product>[],
}) {
  final products = menu.isEmpty ? Catalog.products : menu;
  final part = dayPartFor(now);

  final counts = <String, int>{};
  for (final order in history) {
    if (dayPartFor(order.placedAt) != part) continue;
    for (final photo in order.photos) {
      final dish = products.where((p) => p.imageAsset == photo).firstOrNull;
      if (dish != null) counts[dish.id] = (counts[dish.id] ?? 0) + 1;
    }
  }

  // A dish with a photograph comes before one without, then the dishes this
  // part of the day actually carries, then the menu's own order.
  final ranked = products.toList(growable: false);
  final indexed = <int, Product>{
    for (var i = 0; i < ranked.length; i++) i: ranked[i],
  };
  final order = indexed.keys.toList()
    ..sort((a, b) {
      final pa = indexed[a]!;
      final pb = indexed[b]!;
      final photoA = pa.imageAsset != null ? 1 : 0;
      final photoB = pb.imageAsset != null ? 1 : 0;
      if (photoA != photoB) return photoB.compareTo(photoA);
      final countA = counts[pa.id] ?? 0;
      final countB = counts[pb.id] ?? 0;
      if (countA != countB) return countB.compareTo(countA);
      return a.compareTo(b);
    });
  return <Product>[for (final i in order) indexed[i]!];
}

/// The menu, ranked for the part of the day the reader is in.
final FutureProvider<List<Product>> homePopularProvider =
    FutureProvider<List<Product>>((ref) async {
      final gateway = ref.watch(ordersProvider);
      final uid = ref.watch(authProvider)?.user?.uid;
      final now = ref.watch(clockProvider)();
      // The menu being ranked is the shop's, not the bundled catalogue's: a
      // ranking over dishes the shop does not sell would put a card on the
      // home screen that a person cannot order.
      final menu = await ref.watch(allProductsProvider.future);
      if (gateway == null || uid == null) {
        return rankForDayPart(const <Order>[], now: now, menu: menu);
      }
      final history = await gateway.watch(uid).first;
      return rankForDayPart(history, now: now, menu: menu);
    });
