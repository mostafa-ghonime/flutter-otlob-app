import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/screens/gallery/component_gallery_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/screens/profile/addresses_screen.dart';
import 'package:otlob_app/screens/profile/help_support_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';

import '../support/control_sweep.dart';

/// The control sweep: every control on fifteen screens, pressed once.
///
/// It ran in three files of five screens for one reason - a photograph decoded
/// at the source's 1200 points, so a process that carried fifteen screens ran
/// out of memory and reported the screens it had not reached as failures. The
/// photographs now decode at the size they are drawn, which is the pressure
/// that forced the split, so it is one file again: a workaround that outlives
/// its cause is a second thing to keep true.
void main() {
  controlSweepGroup(<String, Widget Function()>{
    'home': () => const HomeScreen(),
    'explore': () => const ExploreScreen(),
    'cart with a line': () => const CartScreen(),
    'product': () => ProductDetailsScreen(product: Catalog.products.first),
    'filter': () =>
        FilterScreen(title: 'Everything', products: Catalog.products),
    'restaurant': () =>
        RestaurantDetailsScreen(restaurant: Catalog.restaurants.first),
    'orders': () => const OrdersScreen(),
    'notifications': () => const NotificationsScreen(),
    'profile': () => const ProfileScreen(),
    'settings': () => const SettingsScreen(),
    'addresses': () => const AddressesScreen(),
    'help': () => const HelpSupportScreen(),
    'login': () => const LoginScreen(),
    'onboarding': () => const OnboardingScreen(),
    'gallery': () => const ComponentGalleryScreen(),
  });
}
