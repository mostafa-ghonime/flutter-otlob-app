import 'package:flutter/material.dart';

import 'data/catalog.dart';
import 'routes.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/filter/filter_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/product/product_details_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/profile/addresses_screen.dart';
import 'screens/profile/help_support_screen.dart';
import 'screens/profile/settings_screen.dart';
import 'screens/restaurant/restaurant_details_screen.dart';
import 'screens/restaurants/restaurants_screen.dart';
import 'screens/shell/shell_scaffold.dart';
import 'services/app_services.dart';
import 'services/auth_service.dart';
import 'widgets/services_banner.dart';
import 'state/cart_model.dart';
import 'theme/app_theme.dart';

/// Hands the one [CartModel] to every screen below it.
class CartScope extends InheritedNotifier<CartModel> {
  const CartScope({required CartModel cart, required super.child, super.key})
      : super(notifier: cart);

  static CartModel of(BuildContext context) {
    final CartScope? scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'CartScope was not found above this widget.');
    return scope!.notifier!;
  }
}

class OtlobApp extends StatefulWidget {
  const OtlobApp({this.cart, super.key});

  /// Tests inject their own cart; the app creates one when this is null.
  final CartModel? cart;

  @override
  State<OtlobApp> createState() => _OtlobAppState();
}

class _OtlobAppState extends State<OtlobApp> {
  late final CartModel _cart = widget.cart ?? CartModel();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final _RouteTracker _routes = _RouteTracker();

  @override
  void initState() {
    super.initState();
    AppServices.auth?.addListener(_onAuthChanged);
    // The app draws before Firebase answers, so there is no session to listen
    // to yet. When the answer arrives, this is where the app starts listening
    // and re-reads the session, which is what brings a URL that opened on a
    // protected route back to that route instead of leaving the person at the
    // login screen.
    AppServices.ready.addListener(_onServicesReady);
    if (AppServices.ready.value) {
      // Firebase answered before this widget existed; read the session now
      // instead of waiting for a notification that has already been sent.
      _onServicesReady();
    }
  }

  void _onServicesReady() {
    final AuthService? auth = AppServices.auth;
    auth?.removeListener(_onAuthChanged);
    auth?.addListener(_onAuthChanged);
    _onAuthChanged();
    // Firebase answers behind the first frame, and the scope below is only put
    // over the app when there is a service to hand out. Without this rebuild
    // the scope never appears on that load, so every screen keeps reading null
    // and the GitHub button answers "not part of this build". Row 186.
    if (mounted) {
      setState(() {});
    }
  }

  /// The session alone decides which side of the door a person stands on, in
  /// both directions.
  ///
  /// A sign up or a sign in lands on Home the moment the session exists, even
  /// when the state stream only speaks after the screen has already asked for a
  /// route. A session that ends, by signing out or by expiring, goes to the
  /// login screen at once and takes the stale screen with it. The stream can
  /// also carry a null user for a moment in the middle of a sign up, so the
  /// decision is read from the session itself, never from that emission.
  void _onAuthChanged() {
    final AuthService? auth = AppServices.auth;
    if (auth == null) {
      return;
    }
    final NavigatorState? navigator = _navigatorKey.currentState;
    if (navigator == null) {
      return;
    }
    final String? here = _routes.current;
    if (auth.isSignedIn) {
      if (here == AppRoutes.login || here == AppRoutes.signup) {
        navigator.pushNamedAndRemoveUntil(AppRoutes.home, (Route<dynamic> _) => false);
      }
      return;
    }
    if (here == AppRoutes.login ||
        here == AppRoutes.signup ||
        here == AppRoutes.onboarding) {
      return;
    }
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (Route<dynamic> _) => false);
  }

  @override
  void dispose() {
    AppServices.ready.removeListener(_onServicesReady);
    AppServices.auth?.removeListener(_onAuthChanged);
    if (widget.cart == null) {
      _cart.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthService? auth = AppServices.auth;
    // Every route behind the door needs a session. The auth screens are the
    // only ones a visitor without one can reach, and a URL that lands anywhere
    // else bounces to the login screen. Row 145.
    const Set<String> openRoutes = <String>{
      AppRoutes.onboarding,
      AppRoutes.login,
      AppRoutes.signup,
    };
    final Map<String, WidgetBuilder> builders = <String, WidgetBuilder>{
      AppRoutes.onboarding: (BuildContext context) => const OnboardingScreen(),
      AppRoutes.login: (BuildContext context) => const LoginScreen(),
      AppRoutes.signup: (BuildContext context) => const SignUpScreen(),
      AppRoutes.home: (BuildContext context) => const ShellScaffold(initialIndex: 0),
      AppRoutes.explore: (BuildContext context) => const ShellScaffold(initialIndex: 1),
      AppRoutes.cart: (BuildContext context) => const ShellScaffold(initialIndex: 2),
      AppRoutes.orders: (BuildContext context) => const ShellScaffold(initialIndex: 3),
      AppRoutes.profile: (BuildContext context) => const ShellScaffold(initialIndex: 4),
      AppRoutes.restaurants: (BuildContext context) => const RestaurantsScreen(),
      AppRoutes.filterBrand: (BuildContext context) => FilterScreen(
            title: 'Costa',
            products: Catalog.productsForBrand('Costa'),
          ),
      AppRoutes.filterCategory: (BuildContext context) => FilterScreen(
            title: 'Latte',
            products: Catalog.productsForCategory('latte'),
          ),
      AppRoutes.product: (BuildContext context) => ProductDetailsScreen(
            product: Catalog.productById('double-truffle-burger'),
          ),
      AppRoutes.restaurant: (BuildContext context) => RestaurantDetailsScreen(
            restaurant: Catalog.restaurantById('burger-house'),
          ),
      AppRoutes.addresses: (BuildContext context) => const AddressesScreen(),
      AppRoutes.settings: (BuildContext context) => const SettingsScreen(),
      AppRoutes.support: (BuildContext context) => const HelpSupportScreen(),
      AppRoutes.notifications: (BuildContext context) => const NotificationsScreen(),
    };
    Widget app = MaterialApp(
        title: 'OTLOB',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: _navigatorKey,
        navigatorObservers: <NavigatorObserver>[_routes],
        // The app draws before Firebase answers, so it has one line to say when
        // the answer is that there is no connection. It waits two seconds first.
        builder: (BuildContext context, Widget? child) =>
            ServicesBanner(child: child ?? const SizedBox.shrink()),
        initialRoute: AppRoutes.onboarding,
        onGenerateRoute: (RouteSettings settings) {
          final String asked = settings.name ?? AppRoutes.onboarding;
          // Read the session now, not the value this build captured: the app
          // draws before Firebase answers, so the captured one is null on the
          // first frame and a route asked for afterwards would be refused.
          final bool signedIn = AppServices.auth?.isSignedIn ?? false;
          final String name =
              openRoutes.contains(asked) || signedIn ? asked : AppRoutes.login;
          final WidgetBuilder? builder = builders[name];
          if (builder == null) {
            return null;
          }
          return MaterialPageRoute<void>(
            settings: RouteSettings(name: name),
            builder: builder,
          );
        },
      );
    if (auth != null) {
      app = AuthScope(notifier: auth, child: app);
    }
    return CartScope(cart: _cart, child: app);
  }
}

/// Keeps the name of the route on top, so a session change knows whether the
/// person is already on a screen behind the door or still at it.
class _RouteTracker extends NavigatorObserver {
  String? current;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    current = route.settings.name;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    current = newRoute?.settings.name;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    current = previousRoute?.settings.name;
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    current = previousRoute?.settings.name;
  }
}
