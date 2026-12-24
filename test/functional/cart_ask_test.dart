import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';
import '../support/fake_notifications.dart';
import '../support/fake_orders.dart';
import '../support/harness.dart';

/// The question comes before the claim.
///
/// The restaurant page used to keep a basket of its own: tapping Add on
/// another store's page ticked the row, toasted "added" and moved the cart bar
/// to a total that existed nowhere, while the cart still held the first store's
/// order and nobody had been asked whether to clear it. These tests hold the
/// page to one rule: nothing on it may claim an add that has not happened.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppServices.auth = FakeAuth(user: const AppUser(uid: 'u1'));
    AppServices.orders = FakeOrders();
    AppServices.notifications = FakeNotifications(const <AppNotification>[]);
    AppServices.ready.value = true;
  });

  tearDown(() {
    AppServices.auth = null;
    AppServices.orders = null;
    AppServices.notifications = null;
  });

  /// A cart that already belongs to Burger House, opened on Luigi's Oven.
  Future<CartModel> pumpForeignCart(WidgetTester tester) async {
    useTallPhone(tester);
    final cart = CartModel()
      ..add(Catalog.menuFor('burger-house').first);
    final before = (cart.itemCount, cart.subtotal);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => cart),
          authProvider.overrideWith((ref) => AppServices.auth),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: GoRouter(
            initialLocation: '/screen',
            routes: <RouteBase>[
              GoRoute(
                path: '/screen',
                builder: (context, state) => RestaurantDetailsScreen(
                  restaurant: Catalog.restaurantById('luigis-oven'),
                ),
              ),
              ...buildRoutes(),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // The bar is the cart before anything is tapped, and it says whose cart it
    // is: the customer is looking at Burger House's order on Luigi's page.
    expect(find.text('Burger House cart'), findsOneWidget);
    expect(find.text('${before.$1} item'), findsOneWidget);

    return cart;
  }

  testWidgets('a foreign dish asks first and claims nothing until answered', (
    tester,
  ) async {
    final cart = await pumpForeignCart(tester);
    final before = (cart.itemCount, cart.subtotal);

    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // The question is up, and nothing behind it has moved.
    expect(find.text('Start a new cart?'), findsOneWidget);
    expect(cart.itemCount, before.$1);
    expect(cart.subtotal, before.$2);
    expect(find.textContaining('added'), findsNothing);
    expect(find.text('${before.$1} item'), findsOneWidget);

    // Keeping the cart puts the page back exactly where it was.
    await tester.tap(find.text('Keep my cart'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Start a new cart?'), findsNothing);
    expect(cart.itemCount, before.$1);
    expect(cart.subtotal, before.$2);
    expect(find.textContaining('added'), findsNothing);
    expect(find.text('Burger House cart'), findsOneWidget);
    expect(find.text('${before.$1} item'), findsOneWidget);
  });

  testWidgets('answering start new cart is the only way the cart changes', (
    tester,
  ) async {
    final cart = await pumpForeignCart(tester);

    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start new cart'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // One store's food, the new one: the old cart is gone, the new dish is in,
    // and the bar now reads this restaurant's cart and fee.
    expect(cart.vendor, "Luigi's Oven");
    expect(cart.itemCount, 1);
    expect(find.text('Your cart'), findsOneWidget);
    expect(find.textContaining('added to your cart'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
  });
}
