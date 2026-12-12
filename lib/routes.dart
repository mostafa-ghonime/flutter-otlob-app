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
  static const String restaurant = '/restaurant';
}
