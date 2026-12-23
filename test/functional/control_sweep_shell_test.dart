import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';

import '../support/control_sweep.dart';

/// The control sweep, second five screens: the restaurant, the order and the
/// account's own pages.
void main() {
  controlSweepGroup(<String, Widget Function()>{
    'restaurant': () =>
        RestaurantDetailsScreen(restaurant: Catalog.restaurants.first),
    'orders': () => const OrdersScreen(),
    'notifications': () => const NotificationsScreen(),
    'profile': () => const ProfileScreen(),
    'settings': () => const SettingsScreen(),
  });
}
