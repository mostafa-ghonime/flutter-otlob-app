import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/overlay_depth.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/auth/signup_screen.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/screens/gallery/component_gallery_screen.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/orders/order_tracking_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/screens/profile/addresses_screen.dart';
import 'package:otlob_app/screens/profile/favourites_screen.dart';
import 'package:otlob_app/screens/profile/help_support_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/screens/restaurants/restaurants_screen.dart';
import 'package:otlob_app/screens/shell/shell_scaffold.dart';
import 'package:otlob_app/screens/splash/splash_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_gateway.dart';

/// What a typed or stale URL shows when it names something this build does not
/// have. It replaces the old behaviour, where the route quietly drew a
/// stand-in product.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({required this.what, super.key});

  final String what;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'That $what is not on the menu.',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The arguments a filter screen needs, carried through the route instead of
/// built into it, so the URL stays one path and the screen gets its own data.
class FilterArgs {
  const FilterArgs(this.title, this.products);

  final String title;
  final List<Product> products;
}

/// The routes a visitor without a session may reach.
const Set<String> openRoutes = <String>{
  AppRoutes.splash,
  // The component gallery is a working page, not a private one: it holds no
  // account data, and the style gate has to be reachable without a session.
  AppRoutes.gallery,
  AppRoutes.onboarding,
  AppRoutes.login,
  AppRoutes.signup,
};

/// The session gate, as a redirect.
///
/// It reads the session itself, never the state stream: the stream can carry a
/// null user for a moment in the middle of a sign up, and a gate that believed
/// it would throw the person back to the door mid-flow.
String? sessionRedirect(BuildContext context, GoRouterState state) {
  // No session service at all means Firebase never started: the app is on its
  // bundled data and the banner says so. Gating here would bounce a person
  // between home and the login screen, because the login screen's offline path
  // goes home and this gate would send it straight back.
  if (AppServices.auth == null) {
    return null;
  }
  final signedIn = AppServices.auth?.isSignedIn ?? false;
  final here = state.matchedLocation;
  if (signedIn) {
    return here == AppRoutes.login || here == AppRoutes.signup
        ? AppRoutes.home
        : null;
  }
  return openRoutes.contains(here) ? null : AppRoutes.login;
}

/// Tells the router to re-run the gate when the session changes, or when
/// Firebase answers behind the first frame.
class SessionRefresh extends ChangeNotifier {
  SessionRefresh() {
    AppServices.ready.addListener(_follow);
    _follow();
  }

  void _follow() {
    final auth = AppServices.auth;
    if (identical(auth, _auth)) {
      notifyListeners();
      return;
    }
    _auth?.removeListener(notifyListeners);
    _auth = auth;
    _auth?.addListener(notifyListeners);
    notifyListeners();
  }

  AuthGateway? _auth;

  @override
  void dispose() {
    AppServices.ready.removeListener(_follow);
    _auth?.removeListener(notifyListeners);
    super.dispose();
  }
}

/// The route table: one place, path to screen, every route the app has.
List<RouteBase> buildRoutes() {
  return <RouteBase>[
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      builder: (context, state) => const SignUpScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const ShellScaffold(initialIndex: 0),
    ),
    GoRoute(
      path: AppRoutes.explore,
      builder: (context, state) => const ShellScaffold(initialIndex: 1),
    ),
    GoRoute(
      path: AppRoutes.cart,
      builder: (context, state) => const ShellScaffold(initialIndex: 2),
    ),
    GoRoute(
      path: AppRoutes.orders,
      builder: (context, state) => const ShellScaffold(initialIndex: 3),
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const ShellScaffold(initialIndex: 4),
    ),
    GoRoute(
      path: AppRoutes.restaurants,
      // A cuisine chip carries the cuisine it stands for, so the list it opens
      // is the kitchens that serve it rather than the whole city.
      builder: (context, state) =>
          RestaurantsScreen(cuisineId: state.extra as String?),
    ),
    GoRoute(
      path: AppRoutes.filterBrand,
      builder: (context, state) {
        final args = state.extra as FilterArgs?;
        return FilterScreen(
          title: args?.title ?? 'Costa',
          products: args?.products ?? Catalog.productsForBrand('Costa'),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.filterCategory,
      builder: (context, state) {
        final args = state.extra as FilterArgs?;
        return FilterScreen(
          title: args?.title ?? 'Latte',
          products: args?.products ?? Catalog.productsForCategory('latte'),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.productPattern,
      // A dish opens out of the list it was found in: the list and the dish
      // travel on the same axis, so the reader keeps the place they came from.
      // A dish is opened, not navigated to: the card the reader pressed grows
      // into the page's header, so the page itself must not slide in beside it.
      // It fades through instead, and the only thing that travels is the
      // photograph, at the shared element's own duration.
      builder: (context, state) {
        final product = Catalog.maybeProductById(
          state.pathParameters['id'] ?? '',
        );
        return product == null
            ? const NotFoundScreen(what: 'product')
            : ProductDetailsScreen(product: product);
      },
    ),
    GoRoute(
      path: AppRoutes.restaurantPattern,
      builder: (context, state) {
        final restaurant = Catalog.maybeRestaurantById(
          state.pathParameters['id'] ?? '',
        );
        return restaurant == null
            ? const NotFoundScreen(what: 'restaurant')
            : RestaurantDetailsScreen(restaurant: restaurant);
      },
    ),
    GoRoute(
      path: AppRoutes.favourites,
      builder: (context, state) => const FavouritesScreen(),
    ),
    GoRoute(
      path: AppRoutes.addresses,
      builder: (context, state) => const AddressesScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.support,
      builder: (context, state) => const HelpSupportScreen(),
    ),
    GoRoute(
      path: AppRoutes.confirmation,
      // A confirmation is not a step further in: there is nothing to come back
      // from, so it does not travel. It fades through, which is the motion the
      // spec gives a change of state rather than a change of place.
      builder: (context, state) => OrderConfirmationScreen(
        order: state.extra is Order ? state.extra! as Order : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.orderTracking,
      // Tracking is a level deeper than the order it belongs to.
      builder: (context, state) => OrderTrackingScreen(
        order: (state.extra as Order?) ?? Catalog.orders.first,
      ),
    ),
    // The component gallery is a page of specimens: its buttons are there to
    // be looked at and hovered, not to act. It is a development tool, so it is
    // not a route a release build carries: a page of dead controls reachable by
    // URL in a shipped app is the same defect as a button that does nothing.
    if (kDebugMode)
      GoRoute(
        path: AppRoutes.gallery,
        builder: (context, state) => const ComponentGalleryScreen(),
      ),
    GoRoute(
      path: AppRoutes.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),
  ];
}

GoRouter createRouter({String initialLocation = AppRoutes.splash}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: buildRoutes(),
    redirect: sessionRedirect,
    refreshListenable: SessionRefresh(),
    // Every sheet and dialog is a popup route, so this is the one place that
    // knows how deep the modals are without any screen reporting it.
    observers: <NavigatorObserver>[OverlayDepthObserver()],
  );
}

final Provider<GoRouter> routerProvider = Provider<GoRouter>(
  (ref) => createRouter(),
);
