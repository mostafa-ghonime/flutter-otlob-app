import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';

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
  static const String favourites = '/profile/favourites';
  static const String addresses = '/profile/addresses';
  static const String settings = '/profile/settings';
  static const String support = '/profile/support';
  static const String notifications = '/notifications';
  static const String orderTracking = '/orders/track';
  static const String confirmation = '/confirmation';
  static const String gallery = '/gallery';
  static const String splash = '/splash';
}

/// One page transition for the whole app: the new screen fades in while it
/// settles up a few pixels, and it leaves faster than it arrives.
///
/// It replaces MaterialPageRoute everywhere so a push behaves the same on
/// Android, on iOS and in the web build, and it collapses to an instant swap
/// when the platform asks for reduced motion.
Route<T> fadeThroughRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: AppMotion.slow,
    reverseTransitionDuration: AppMotion.base,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AppMotion.reduced(context)) {
        return child;
      }
      final Animation<double> curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.emphasised,
        reverseCurve: AppMotion.exit,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
