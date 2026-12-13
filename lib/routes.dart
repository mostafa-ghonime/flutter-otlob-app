import 'package:flutter/material.dart';

import 'motion/app_motion.dart';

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
  static const String addresses = '/profile/addresses';
  static const String settings = '/profile/settings';
  static const String support = '/profile/support';
  static const String notifications = '/notifications';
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
    pageBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) =>
        builder(context),
    transitionsBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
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
