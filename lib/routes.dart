/// Named routes. Every screen is reachable by URL, which keeps the web build
/// deep linkable and lets the screenshots visit each screen directly.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';

  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String profile = '/profile';
  static const String restaurants = '/restaurants';
  static const String filterBrand = '/filter/brand';
  static const String filterCategory = '/filter/category';
  static const String product = '/product';
  static const String productPattern = '/product/:id';

  /// The path for one product, so a link survives a reload: the id is in the
  /// URL rather than in a route argument a cold load cannot restore.
  static String productPath(String id) => '/product/$id';
  static const String restaurant = '/restaurant';
  static const String restaurantPattern = '/restaurant/:id';

  static String restaurantPath(String id) => '/restaurant/$id';

  /// A dish inside the restaurant it belongs to.
  ///
  /// The address carries both, and the screen stack carries both with it: a
  /// reload lands on the dish with the restaurant behind it, and Back returns
  /// to that restaurant rather than to the front door. A dish on its own
  /// top-level path could keep the address or the stack, never both.
  /// A restaurant opened from the list it was found in. The list stays behind
  /// it in the stack, so Back returns to the list and a reload lands on the
  /// restaurant, with the address carrying both.
  static String restaurantInListPath(String id) => '/restaurants/$id';

  static const String restaurantDishPattern = '/restaurant/:id/dish/:dish';
  static String restaurantDishPath(String restaurantId, String productId) =>
      '/restaurant/$restaurantId/dish/$productId';
  static const String favourites = '/profile/favourites';
  static const String addresses = '/profile/addresses';
  static const String settings = '/profile/settings';
  static const String support = '/profile/support';
  static const String notifications = '/notifications';
  static const String orderTracking = '/orders/track';

  /// One order inside the list it came from, addressed by its number without
  /// the '#': a '#' in the path would end the address at that character. The
  /// list stays behind it, so Back returns to My Orders and a reload lands on
  /// the order.
  static const String orderInListPattern = '/orders/:number';
  static String orderInListPath(String number) =>
      '/orders/${number.replaceAll('#', '')}';
  static const String confirmation = '/confirmation';
  static const String brands = '/brands';
  static const String brandPattern = '/brand/:id';
  static String brandPath(int id) => '/brand/$id';
  static const String apiDishPattern = '/dish/:id';
  static String apiDishPath(int id) => '/dish/$id';

  static const String gallery = '/gallery';
  static const String splash = '/splash';
}
