import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/overlay_depth.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/auth/signup_screen.dart';
import 'package:otlob_app/screens/brand/brand_menu_screen.dart';
import 'package:otlob_app/screens/brand/brands_screen.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/screens/filter/shop_filter_screen.dart';
import 'package:otlob_app/screens/gallery/component_gallery_screen.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/orders/order_by_number_screen.dart';
import 'package:otlob_app/screens/orders/order_tracking_screen.dart';
import 'package:otlob_app/screens/product/api_product_screen.dart';
import 'package:otlob_app/screens/profile/addresses_screen.dart';
import 'package:otlob_app/screens/profile/favourites_screen.dart';
import 'package:otlob_app/screens/profile/help_support_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
import 'package:otlob_app/screens/restaurants/restaurants_screen.dart';
import 'package:otlob_app/screens/shell/shell_scaffold.dart';
import 'package:otlob_app/screens/splash/splash_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_gateway.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/widgets/scene/error_scene.dart';

/// A fresh key for the navigator a router builds its shell on.
///
/// The five destinations live in one shell, and a page opened from a tab - an
/// order, a favourite, the settings - names this navigator as its parent so it
/// opens above the shell rather than inside it. That keeps the address, the
/// stack and the frame agreeing: the address names the tab, the page covers
/// the bar, and Back returns to the tab it came from.
///
/// One key per router, never one key shared: two routers holding the same key
/// hold the same Navigator, and a page pushed by the first survives into the
/// second, which is a stack nobody built.
GlobalKey<NavigatorState> newRootNavigatorKey() =>
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// What a typed or stale URL shows when it names something this build does not
/// have. It replaces the old behaviour, where the route quietly drew a
/// stand-in product.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({required this.what, super.key});

  final String what;

  @override
  Widget build(BuildContext context) {
    // Drawn in the app's own language, not as a sentence on a bare page: this
    // is one of the app's error states, so it uses the same composition every
    // other failed screen uses - the thing that is missing, still on the page,
    // with the message on glass over it and one way forward.
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        // The scene fills the page it is given: it sizes itself from tight
        // constraints, and inside a loose one it draws nothing at all.
        child: Column(
          children: <Widget>[
            Expanded(
              child: ErrorScene(
                subject: what == 'page' ? 'Page not found' : 'Not on the menu',
                // A customer's sentence, not ours: the app has no parts to
                // speak of, and nothing was "not part of" anything - the address
                // simply did not lead anywhere.
                title: what == 'page'
                    ? 'We could not find that page'
                    : 'That $what is not here',
                message: what == 'page'
                    ? 'Check the address, or head back and start again.'
                    : 'That $what is not on the menu.',
                actionLabel: 'Back to home',
                onRetry: () => context.go(AppRoutes.home),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The arguments a filter screen needs, carried through the route instead of
/// built into it, so the URL stays one path and the screen gets its own data.
class FilterArgs {
  const FilterArgs(
    this.title,
    this.products, {
    this.brandId,
    this.categoryId,
    this.initialQuery = '',
  });

  final String title;

  /// The answer the tap already had, so the screen opens on the shop's list
  /// instead of on a spinner for an answer it is holding.
  final List<Product> products;

  /// The shop's own ids for what is being looked at. The screen asks the shop
  /// with them when the words in the field change: a search is the shop's
  /// question to answer, not a filter of the page already in memory.
  final int? brandId;
  final int? categoryId;

  /// The words the person already typed, so the field carries them and an
  /// empty answer can name them.
  final String initialQuery;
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
/// A capture build, and only a capture build, opens the gates.
///
/// It is a compile-time flag: a release build without `--dart-define=CAPTURE=true`
/// compiles the same gate as before, so nothing here can open the app for a
/// person using it. It exists so a screenshot harness can reach a screen
/// without inventing a session it does not have.
const bool _captureBuild = bool.fromEnvironment('CAPTURE');

String? sessionRedirect(BuildContext context, GoRouterState state) {
  if (_captureBuild) {
    return null;
  }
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

/// What a tab route builds.
///
/// The shell paints the five tabs itself, so every one of them stays mounted
/// while the address names which is open. The route carries the address and
/// nothing else, which is the point: one shell, five places.
Widget _tabPage(BuildContext context, GoRouterState state) =>
    const SizedBox.shrink();

/// The route table: one place, path to screen, every route the app has.
///
/// [rootKey] is the navigator the router puts the shell on; the pages that
/// open above the shell hang from it.
List<RouteBase> buildRoutes(GlobalKey<NavigatorState> rootKey) {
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
    // The five destinations are one shell with five addresses, not five copies
    // of the shell.
    //
    // Built as five top-level routes, a tab was state inside the shell rather
    // than a place: the address never moved, a reload of a tab came back to
    // Home, and asking the router to move the address while the bar was laying
    // out tore a RenderFlex out from under its own layout pass. Here the
    // address is the tab. The shell reads which one is open from the location,
    // a tap asks the router for that address, and the shell itself is never
    // replaced, so nothing is disposed mid-layout.
    ShellRoute(
      builder: (context, state, child) => const ShellScaffold(),
      routes: <RouteBase>[
        GoRoute(path: AppRoutes.home, builder: _tabPage),
        GoRoute(path: AppRoutes.explore, builder: _tabPage),
        GoRoute(path: AppRoutes.cart, builder: _tabPage),
        GoRoute(
          path: AppRoutes.orders,
          builder: _tabPage,
          routes: <RouteBase>[
            // The literal first: ':number' would match "track" as a number and
            // swallow the tracking screen, which then said "Order #track is not
            // on this account".
            GoRoute(
              path: 'track',
              parentNavigatorKey: rootKey,
              // Tracking is reached with an order in hand. Opened without one
              // it is still a real destination: an id in the address opens that
              // order, and no id at all opens the list they are tracked from.
              // It used to build a second shell of its own here, a frame inside
              // the frame.
              redirect: (context, state) {
                if (state.extra is Order) {
                  return null;
                }
                final id = int.tryParse(state.uri.queryParameters['id'] ?? '');
                return id == null
                    ? AppRoutes.orders
                    : AppRoutes.orderInListPath('$id');
              },
              builder: (context, state) =>
                  OrderTrackingScreen(order: state.extra! as Order),
            ),
            // One order, inside the list it came from: the list stays behind
            // it, so Back returns to My Orders and a reload lands on the order.
            GoRoute(
              path: ':number',
              parentNavigatorKey: rootKey,
              builder: (context, state) => OrderByNumberScreen(
                number: state.pathParameters['number'] ?? '',
              ),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: _tabPage,
          // The profile's own screens are children of it, not four more
          // top-level paths that happen to start with "/profile". Declared
          // top-level, going to one of them built a stack of one page: the
          // address was right but Back went Home instead of back to the
          // profile. They open above the shell, on the root navigator, so the
          // bar stays beneath them.
          routes: <RouteBase>[
            GoRoute(
              path: 'favourites',
              parentNavigatorKey: rootKey,
              builder: (context, state) => const FavouritesScreen(),
            ),
            GoRoute(
              path: 'addresses',
              parentNavigatorKey: rootKey,
              builder: (context, state) => const AddressesScreen(),
            ),
            GoRoute(
              path: 'settings',
              parentNavigatorKey: rootKey,
              builder: (context, state) => const SettingsScreen(),
            ),
            GoRoute(
              path: 'support',
              parentNavigatorKey: rootKey,
              builder: (context, state) => const HelpSupportScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.restaurants,
      // A cuisine chip carries the cuisine it stands for, so the list it opens
      // is the kitchens that serve it rather than the whole city.
      builder: (context, state) =>
          RestaurantsScreen(cuisineId: state.extra as String?),
      routes: <RouteBase>[
        // The restaurant, inside the list it was found in: the same shape as
        // the dish inside its restaurant, for the same reason.
        GoRoute(
          path: ':id',
          // A restaurant is a brand, and the shop's page for a brand is its
          // menu. The route asks the shop for the id in the address instead of
          // resolving it from the bundle and giving up, which is what made a
          // cold link answer "not on the menu" without asking anything.
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '');
            return id == null
                ? const NotFoundScreen(what: 'restaurant')
                : BrandMenuScreen(brandId: id);
          },
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.filterBrand,
      builder: (context, state) {
        final args = state.extra as FilterArgs?;
        if (args != null) {
          return FilterScreen(
            title: args.title,
            products: args.products,
            brandId: args.brandId,
            categoryId: args.categoryId,
            initialQuery: args.initialQuery,
          );
        }
        // A cold link carries the question, not an answer: the brand id and
        // its name travel in the address, and the screen asks the shop. There
        // is no bundled list behind this, so a reload can never show a menu
        // from a catalogue the shop does not sell.
        final id = int.tryParse(state.uri.queryParameters['brandId'] ?? '');
        return ShopFilterScreen(
          title: state.uri.queryParameters['title'] ?? 'This brand',
          brandId: id,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.filterCategory,
      builder: (context, state) {
        final args = state.extra as FilterArgs?;
        if (args != null) {
          return FilterScreen(
            title: args.title,
            products: args.products,
            brandId: args.brandId,
            categoryId: args.categoryId,
            initialQuery: args.initialQuery,
          );
        }
        final id = int.tryParse(state.uri.queryParameters['categoryId'] ?? '');
        // A search carries its words in the address: a reload of a search
        // address asks the shop the same question instead of landing on an
        // unnamed category with an empty field.
        final String search = state.uri.queryParameters['q'] ?? '';
        return ShopFilterScreen(
          title: search.isNotEmpty
              ? search
              : state.uri.queryParameters['title'] ?? 'This category',
          categoryId: id,
          search: search.isEmpty ? null : search,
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
        final id = state.pathParameters['id'] ?? '';
        // A dish's id is the shop's number now, so this opens the shop's dish.
        // The bundled lookup stays for a link that still carries a bundled id:
        // it is the only way such a link resolves at all, and it is not what
        // any screen navigates with.
        final shopId = int.tryParse(id);
        if (shopId != null) {
          return ApiProductScreen(productId: shopId);
        }
        // A dish is the shop's number. An address that is not a number is not
        // a dish the shop has, and the app does not keep a second catalogue to
        // draw one out of: the page says so.
        return const NotFoundScreen(what: 'product');
      },
    ),
    // The catalogue's own surfaces: the brands it sells, one brand's menu, and
    // one dish. They sit beside the bundled screens until the bundled ones are
    // replaced, and nothing on them reads the bundled catalogue.
    GoRoute(
      path: AppRoutes.brands,
      builder: (context, state) => const BrandsScreen(),
    ),
    GoRoute(
      path: AppRoutes.brandPattern,
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        return id == null
            ? const NotFoundScreen(what: 'brand')
            : BrandMenuScreen(brandId: id);
      },
    ),
    GoRoute(
      path: AppRoutes.apiDishPattern,
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        return id == null
            ? const NotFoundScreen(what: 'dish')
            : ApiProductScreen(productId: id);
      },
    ),
    GoRoute(
      path: AppRoutes.restaurantPattern,
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        return id == null
            ? const NotFoundScreen(what: 'restaurant')
            : BrandMenuScreen(brandId: id);
      },
      routes: <RouteBase>[
        // The dish, inside the restaurant that serves it. This is a child
        // route rather than the top-level /product one so the address and the
        // stack agree: the address says which restaurant and which dish, and
        // the stack has the restaurant underneath for Back.
        GoRoute(
          path: 'dish/:dish',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['dish'] ?? '');
            return id == null
                ? const NotFoundScreen(what: 'product')
                : ApiProductScreen(productId: id);
          },
        ),
      ],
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
      // Tracking follows an order the reader opened. With no order there is
      // nothing to track, and a bundled one would be a journey nobody took.
      builder: (context, state) => state.extra is Order
          ? OrderTrackingScreen(order: state.extra! as Order)
          : const NotFoundScreen(what: 'order'),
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
  return appRouter(initialLocation: initialLocation);
}

/// A router over the app's own table, with any routes a harness needs in front
/// of it. Each call builds its own root navigator key.
GoRouter appRouter({
  required String initialLocation,
  List<RouteBase> extraRoutes = const <RouteBase>[],
}) {
  final GlobalKey<NavigatorState> rootKey = newRootNavigatorKey();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: <RouteBase>[...extraRoutes, ...buildRoutes(rootKey)],
    redirect: sessionRedirect,
    refreshListenable: SessionRefresh(),
    // A URL this build has no screen for. Without this, go_router draws its
    // own error page, which prints the exception itself: "GoException: no
    // routes for location: /favourites-typo" in the middle of a page a
    // customer can open. What the person sees is a sentence and a way back.
    errorBuilder: (context, state) => const NotFoundScreen(what: 'page'),
    // Every sheet and dialog is a popup route, so this is the one place that
    // knows how deep the modals are without any screen reporting it.
    observers: <NavigatorObserver>[OverlayDepthObserver()],
  );
}

final Provider<GoRouter> routerProvider = Provider<GoRouter>(
  (ref) => createRouter(),
);
