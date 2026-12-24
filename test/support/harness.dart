import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

/// Gives the test a tall phone sized surface so long pages build fully.
void useTallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 3900);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// A cart holding two lines from one store. A real account starts empty, so a
/// test that needs a filled cart asks for one explicitly.
///
/// Both lines are Starbucks on purpose: a cart belongs to one store now, so a
/// fixture that mixed two brands would only half fill a cart and every total
/// below it would be measuring the wrong thing.
CartModel designCart() {
  return CartModel()
    ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2)
    ..add(Catalog.productById('iced-coffee'), quantity: 2);
}

/// Wraps a screen in the theme and the cart scope it expects.
Widget wrapScreen(Widget screen, {CartModel? cart, DateTime? now}) {
  return ProviderScope(
    overrides: [
      cartProvider.overrideWith((ref) => cart ?? CartModel()),
      // The bundled catalogue is a fixture now, not the app's source: the
      // screens read the shop, and a test serves it the same shapes the shop
      // serves so a screen is exercised on data rather than on an error.
      allProductsProvider.overrideWith((ref) async => Catalog.products),
      brandsProvider.overrideWith(
        (ref) async => <ApiBrand>[
          for (final brand in Catalog.brands)
            ApiBrand(id: int.tryParse(brand.id) ?? Catalog.brands.indexOf(brand) + 1, name: brand.name),
        ],
      ),
      categoriesProvider.overrideWith(
        (ref) async => <ApiCategory>[
          for (final category in Catalog.categories)
            ApiCategory(
              id: int.tryParse(category.id) ?? Catalog.categories.indexOf(category) + 1,
              name: category.name,
            ),
        ],
      ),
      brandCountsProvider.overrideWith((ref) async => <int, int>{
        for (var i = 0; i < Catalog.brands.length; i++) i + 1: Catalog.productsForBrand(Catalog.brands[i].name).length,
      }),
      categoryCountsProvider.overrideWith((ref) async => <String, int>{
        for (var i = 0; i < Catalog.categories.length; i++)
          '${i + 1}': Catalog.productsForCategory(Catalog.categories[i].id).length,
      }),
      if (now != null) clockProvider.overrideWithValue(() => now),
    ],
    // The categories rail drifts for as long as it is on screen, so a screen
    // with the rail on it never settles on its own. A test asks for the same
    // thing the platform's reduced-motion setting asks for, and the drift gets
    // its own test where the setting is off and the clock is driven by hand.
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: MaterialApp.router(
      theme: AppTheme.light,
      // The app disables it; the harness has to as well, or every golden and
      // every screenshot carries a red diagonal nobody can tell from design.
      debugShowCheckedModeBanner: false,
      // The screens navigate through the router now, so a pumped screen needs
      // one above it. The real table is mounted too, so a tap that leaves the
      // screen lands on the screen it would land on in the app.
      routerConfig: GoRouter(
        initialLocation: '/screen',
        routes: <RouteBase>[
          GoRoute(
            path: '/screen',
            // Tab bodies live inside the shell's Scaffold in the app; the tests
            // provide one so a body can be pumped on its own.
            builder: (context, state) =>
                Scaffold(backgroundColor: Colors.transparent, body: screen),
          ),
          ...buildRoutes(),
        ],
      ),
        ),
      ),
    ),
  );
}

/// Pumps a screen and lets the fake loading timers finish.
Future<CartModel> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  CartModel? cart,
  DateTime? now,
}) async {
  useTallPhone(tester);
  final model = cart ?? CartModel();
  await tester.pumpWidget(wrapScreen(screen, cart: model, now: now));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
  return model;
}
