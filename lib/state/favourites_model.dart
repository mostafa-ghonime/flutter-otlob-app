import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:otlob_app/services/favourites_store.dart';

/// The restaurants and dishes the person saved.
///
/// One list, in one place, because three screens draw a heart: the restaurant
/// card, the restaurant page and the dish page. When each kept its own copy,
/// the same restaurant could be saved on one screen and empty on the next, and
/// nothing survived closing the app.
class FavouritesModel extends ChangeNotifier {
  FavouritesModel({
    Set<String> restaurants = const <String>{},
    Set<String> products = const <String>{},
  }) : _restaurants = <String>{...restaurants},
       _products = <String>{...products};

  final Set<String> _restaurants;
  final Set<String> _products;

  /// Read what was saved last time. Called once, at launch, before the shell
  /// draws; a store that cannot be read leaves both lists empty.
  Future<void> load() async {
    final savedRestaurants = await FavouritesStore.readRestaurants();
    final savedProducts = await FavouritesStore.readProducts();
    if (savedRestaurants.isEmpty && savedProducts.isEmpty) {
      return;
    }
    _restaurants
      ..clear()
      ..addAll(savedRestaurants);
    _products
      ..clear()
      ..addAll(savedProducts);
    notifyListeners();
  }

  Set<String> get restaurants => Set<String>.unmodifiable(_restaurants);

  Set<String> get products => Set<String>.unmodifiable(_products);

  bool isFavouriteRestaurant(String id) => _restaurants.contains(id);

  bool isFavouriteProduct(String id) => _products.contains(id);

  int get count => _restaurants.length + _products.length;

  /// True when the id is now saved.
  bool toggleRestaurant(String id) {
    final saved = !_restaurants.remove(id);
    if (saved) {
      _restaurants.add(id);
    }
    notifyListeners();
    unawaited(FavouritesStore.writeRestaurants(_restaurants));
    return saved;
  }

  bool toggleProduct(String id) {
    final saved = !_products.remove(id);
    if (saved) {
      _products.add(id);
    }
    notifyListeners();
    unawaited(FavouritesStore.writeProducts(_products));
    return saved;
  }
}
