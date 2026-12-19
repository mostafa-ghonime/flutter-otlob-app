import 'package:shared_preferences/shared_preferences.dart';

/// What the person saved, kept on the device.
///
/// A favourite is a note to self, not an order: it has to survive the app
/// being closed, and it has to be there before the first frame that draws a
/// heart, or a saved restaurant comes back empty for a moment. So the store
/// reads once at launch and every change writes straight back.
abstract final class FavouritesStore {
  static const String _restaurantsKey = 'mg.favourites.restaurants';
  static const String _productsKey = 'mg.favourites.products';

  static Future<Set<String>> readRestaurants() => _read(_restaurantsKey);

  static Future<Set<String>> readProducts() => _read(_productsKey);

  static Future<void> writeRestaurants(Set<String> ids) =>
      _write(_restaurantsKey, ids);

  static Future<void> writeProducts(Set<String> ids) =>
      _write(_productsKey, ids);

  static Future<Set<String>> _read(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(key) ?? const <String>[]).toSet();
    } on Object {
      // Storage that cannot be read is not a reason to lose the screen: the
      // list starts empty and the first tap writes again.
      return <String>{};
    }
  }

  static Future<void> _write(String key, Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sorted = ids.toList()..sort();
      await prefs.setStringList(key, sorted);
    } on Object {
      // The heart still fills for this session; the next tap tries again.
    }
  }
}
