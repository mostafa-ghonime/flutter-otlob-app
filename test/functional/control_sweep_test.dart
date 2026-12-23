import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';

import '../support/control_sweep.dart';

/// The control sweep, first five screens: the shopping half of the app.
///
/// Fifteen screens in one process is more than this app's photographs leave a
/// small machine, and a run that dies half way reports every screen it did not
/// reach as a failure at once, which reads as fifteen broken screens instead of
/// one tired box. Five screens a file is the ceiling that holds.
void main() {
  controlSweepGroup(<String, Widget Function()>{
    'home': () => const HomeScreen(),
    'explore': () => const ExploreScreen(),
    'cart with a line': () => const CartScreen(),
    'product': () => ProductDetailsScreen(product: Catalog.products.first),
    'filter': () =>
        const FilterScreen(title: 'Everything', products: Catalog.products),
  });
}
