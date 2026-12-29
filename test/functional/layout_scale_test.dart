import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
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
import 'package:otlob_app/screens/restaurants/restaurants_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/harness.dart';

import '../support/fake_auth.dart';
import '../support/fake_notifications.dart';
import '../support/fake_orders.dart';

/// Every screen at the narrowest width the app supports and at twice the text
/// size, which is where a row that fits at 390 and normal type stops fitting.
///
/// The three overflows the sweep found were all of this shape: a fixed row whose
/// content was allowed to grow. This is the same question asked on purpose.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppServices.auth = FakeAuth(user: const AppUser(uid: 'u1'));
    AppServices.orders = FakeOrders();
    AppServices.notifications = FakeNotifications(<AppNotification>[
      AppNotification(
        id: 'n1',
        title: 'Order #10246 is being prepared',
        body: 'The kitchen has your order and has started on it.',
        at: DateTime(2026, 12, 18, 10),
        read: false,
      ),
    ]);
    AppServices.ready.value = true;
  });

  tearDown(() {
    AppServices.auth = null;
    AppServices.orders = null;
    AppServices.notifications = null;
  });

  final screens = <String, Widget Function()>{
    'home': () => const HomeScreen(),
    'explore': () => const ExploreScreen(),
    'cart': () => const CartScreen(),
    'product': () => ProductDetailsScreen(product: Catalog.products.first),
    'filter': () =>
        const FilterScreen(title: 'Everything', products: Catalog.products),
    'restaurant': () =>
        RestaurantDetailsScreen(restaurant: Catalog.restaurants.first),
    'restaurants': () => const RestaurantsScreen(),
    'orders': () => const OrdersScreen(),
    'notifications': () => const NotificationsScreen(),
    'profile': () => const ProfileScreen(),
    'settings': () => const SettingsScreen(),
    'addresses': () => const AddressesScreen(),
    'help': () => const HelpSupportScreen(),
    'login': () => const LoginScreen(),
    'onboarding': () => const OnboardingScreen(),
  };

  for (final entry in screens.entries) {
    for (final scale in <double>[1, 2]) {
      testWidgets('${entry.key} at 320 points and ${scale}x text', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 760) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              cartProvider.overrideWith(
                (ref) => CartModel()..add(Catalog.products.first, quantity: 2),
              ),
              authProvider.overrideWith((ref) => AppServices.auth),
              // The shop is stubbed, so every screen lays out the same state on
              // every run. Left to the real host, the home screen drew its
              // skeleton or its error state depending on how fast the network
              // call failed, and this test passed or failed for reasons that
              // had nothing to do with layout.
              catalogApiProvider.overrideWithValue(fixtureCatalogApi()),
            ],
            child: MediaQuery(
              data: MediaQueryData(
                size: const Size(320, 760),
                textScaler: TextScaler.linear(scale),
                // The categories rail drifts for as long as it is on screen,
                // so a screen carrying it never settles on its own. This test
                // is about layout at 320 points, not about the drift.
                disableAnimations: true,
              ),
              child: MaterialApp.router(
                theme: AppTheme.light,
                debugShowCheckedModeBanner: false,
                routerConfig: appRouter(
                  initialLocation: '/screen',
                  extraRoutes: <RouteBase>[
                    GoRoute(
                      path: '/screen',
                      builder: (context, state) => entry.value() is Scaffold
                          ? entry.value()
                          : Scaffold(body: entry.value()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        // Reduced motion settles sooner, so a screen's own delayed work (the
        // restaurants list waits 500 ms before it draws) is still pending when
        // the tree is disposed unless the clock is moved past it here.
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key} at ${scale}x text has to lay out cleanly',
        );
      });
    }
  }

  // The state the stubbed shop never reaches: the shop itself failing. It is
  // the state that overflowed at 320 points with 2x text, so it gets its own
  // deterministic case rather than turning up by luck when the network is
  // slow.
  testWidgets('home with the shop unreachable at 320 points and 2.0x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 760) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          authProvider.overrideWith((ref) => AppServices.auth),
          allProductsProvider.overrideWith((ref) async => throw StateError('offline')),
          brandsProvider.overrideWith((ref) async => throw StateError('offline')),
          categoriesProvider.overrideWith((ref) async => throw StateError('offline')),
        ],
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 760),
            textScaler: TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: MaterialApp.router(
            theme: AppTheme.light,
            debugShowCheckedModeBanner: false,
            routerConfig: appRouter(
              initialLocation: '/screen',
              extraRoutes: <RouteBase>[
                GoRoute(
                  path: '/screen',
                  builder: (context, state) => const Scaffold(body: HomeScreen()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(
      tester.takeException(),
      isNull,
      reason: 'the unreachable-shop state has to lay out cleanly at 2x text',
    );
    expect(find.text('Try again'), findsOneWidget);
  });
}
