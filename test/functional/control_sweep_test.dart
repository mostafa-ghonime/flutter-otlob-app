import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';

import '../support/control_sweep.dart';

/// The control sweep, in three files of five screens.
///
/// The app's photographs decode at the source's 1200 points, so a process that
/// carries many screens runs out of memory before it finishes and reports every
/// remaining screen as not completed, which reads as a control failing and is
/// not one. Five screens per process fits. This is the test's ceiling, not the
/// app's: when photographs resize on decode, this goes back to one file.
void main() {
  controlSweepGroup(<String, Widget Function()>{
    'home': () => const HomeScreen(),
    'explore': () => const ExploreScreen(),
    'cart with a line': () => const CartScreen(),
    'product': () => ProductDetailsScreen(product: Catalog.products.first),
    'filter': () =>
        FilterScreen(title: 'Everything', products: Catalog.products),
  });
}
