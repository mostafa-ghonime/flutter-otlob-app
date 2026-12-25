import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/core/opening_hours.dart';
import 'package:otlob_app/models/basket_models.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/models/restaurant.dart';

/// The API's shapes, expressed as the app's own models.
///
/// Two rules hold this together:
///
/// The API's data is passed through unchanged - its names, its descriptions,
/// its prices, its pictures. Nothing here rewrites a word or drops a product
/// because it looks wrong; the catalogue is the source's, and the person who
/// owns it decides what it says.
///
/// What the API does not send is not invented. A product has no rating, no
/// option groups and no category picture in the app's sense, so it has none
/// here either. Icons and tints are the app's own presentation and are chosen
/// from the category's name, which is the one thing that ties them to the data.
abstract final class CatalogMapping {
  /// The app's icon for a category, by its name.
  ///
  /// Presentation, not data: the API sends a photograph of a cup where the app
  /// draws a glyph, and the glyph set is the app's own language.
  static IconData iconFor(String category) => switch (category.toLowerCase()) {
    'frappuccino' => Icons.icecream_rounded,
    'latte' => Icons.coffee_rounded,
    'mocha' => Icons.coffee_maker_rounded,
    'macchiato' => Icons.local_drink_rounded,
    'matcha' => Icons.emoji_food_beverage_rounded,
    'cake' => Icons.cake_rounded,
    'donuts' => Icons.donut_large_rounded,
    'salad' => Icons.eco_rounded,
    _ => Icons.restaurant_rounded,
  };

  /// The app's wash for a category, by its name. Presentation, as above.
  static int tintFor(String category) => switch (category.toLowerCase()) {
    'frappuccino' => 6,
    'latte' => 5,
    'mocha' => 7,
    'macchiato' => 2,
    'matcha' => 4,
    'cake' => 1,
    'donuts' => 0,
    'salad' => 3,
    _ => 3,
  };

  static CategoryItem category(ApiCategory category) => CategoryItem(
    id: '${category.id}',
    name: category.name,
    icon: iconFor(category.name),
    tint: tintFor(category.name),
    pictureUrl: category.pictureUrl,
  );

  /// A brand as the tile the app draws for one: its name, its initials and a
  /// tint that belongs to the name rather than to a position in a list.
  static Brand brand(ApiBrand brand) {
    final words = brand.name.trim().split(RegExp(r'\s+'));
    final initials = words.length > 1
        ? '${words.first.characters.first}${words.last.characters.first}'.toUpperCase()
        : brand.name.substring(0, brand.name.length < 2 ? brand.name.length : 2).toUpperCase();
    var hash = 0;
    for (final unit in brand.name.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return Brand(id: '${brand.id}', name: brand.name, initials: initials, tint: hash % 4);
  }

  static Product product(ApiProduct product) => Product(
    id: '${product.id}',
    name: product.name,
    brand: product.brand,
    category: product.category.toLowerCase(),
    price: product.price,
    description: product.description,
    icon: iconFor(product.category),
    tint: tintFor(product.category),
    pictureUrl: product.pictureUrl,
  );

  /// A brand as the app's own restaurant.
  ///
  /// The API's brand carries a name and an id, and nothing else a restaurant
  /// card used to print - no rating, no hours, no fee, no distance. Those are
  /// left empty here rather than filled with a plausible number: a card that
  /// shows nothing is honest, and a card that shows a made-up 4.8 is not.
  static Restaurant restaurantFromBrand(ApiBrand brand) => Restaurant(
    id: '${brand.id}',
    name: brand.name,
    rating: null,
    reviews: null,
    tags: const <String>[],
    deliveryTime: '',
    deliveryFee: null,
    minimumOrder: 0,
    openingHours: const OpeningHours(<int, TradingDay>{}),
    description: '',
    icon: Icons.storefront_rounded,
    tint: 0,
    distanceKm: null,
  );

  /// A basket line as the app's own product, so the cart draws it with the
  /// same card the rest of the app draws.
  ///
  /// The shop's basket carries fewer words than the catalogue does - no
  /// description - and the app does not fill that gap with anything.
  static Product productFromBasket(BasketLine line) => Product(
    id: '${line.productId}',
    name: line.name,
    brand: line.brand ?? '',
    category: (line.category ?? '').toLowerCase(),
    price: line.price,
    description: '',
    icon: iconFor(line.category ?? ''),
    tint: tintFor(line.category ?? ''),
    pictureUrl: line.pictureUrl,
  );

  static List<Product> products(Iterable<ApiProduct> products) =>
      products.map(product).toList(growable: false);
}
