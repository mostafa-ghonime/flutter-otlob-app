import 'package:flutter/material.dart';

import 'data/catalog.dart';
import 'routes.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/filter/filter_screen.dart';
import 'dev/app_flags.dart';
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
  late final CartModel _cart = widget.cart ?? CartModel(seeded: kDemoSeed);

  @override
  void dispose() {
    if (widget.cart == null) {
      _cart.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthService? auth = AppServices.auth;
    Widget app = MaterialApp(
        title: 'OTLOB',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.onboarding,
        routes: <String, WidgetBuilder>{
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
        },
      );
    if (auth != null) {
      app = AuthScope(notifier: auth, child: app);
    }
    return CartScope(cart: _cart, child: app);
  }
}
