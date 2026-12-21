import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

import '../support/fake_auth.dart';
import '../support/fake_notifications.dart';
import '../support/fake_orders.dart';
import '../support/harness.dart';

/// One cart, one total.
///
/// The restaurant page's cart bar and the cart screen are two views of the same
/// cart, and the bar used to charge the restaurant's fee while the cart charged
/// a flat one: 560 on the bar and 570 in the cart, for the same food. This test
/// adds a line, presses View Cart, and reads the same figure on both.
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

  testWidgets('the restaurant bar and the cart quote one cart one total', (
    tester,
  ) async {
    useTallPhone(tester);
    // Burger House charges 15 in the frame, on the bar and on the summary.
    final restaurant = Catalog.restaurants.first;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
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
                builder: (context, state) =>
                    RestaurantDetailsScreen(restaurant: restaurant),
              ),
              ...buildRoutes(),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // The first row of the menu is the first product of this store.
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    String textStartingWith(String prefix) => tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .firstWhere((data) => data.startsWith(prefix));

    final barLine = textStartingWith('Delivery ');
    final barTotal = barLine.split('Total ').last.trim();
    expect(
      barLine,
      contains('Delivery ${restaurant.deliveryFee} EGP'),
      reason: 'the bar charges the store\'s own fee',
    );

    // The person presses the same button they would press, and the cart opens.
    await tester.tap(find.text('View Cart'));
    // The cart screen animates its own arrival; two frames are enough to read
    // the total, and waiting for stillness would wait on motion this test is
    // not about.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    final cartTotal = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .firstWhere((data) => data == barTotal);

    expect(
      cartTotal,
      barTotal,
      reason: 'the bar said $barTotal and the cart says the same',
    );

    // The rows below the total arrive on their own delays. The assertion above
    // is already made, but the frame loop is still holding those timers, and a
    // test that ends with a timer pending fails on the timer rather than on
    // what it checked. Two seconds of clock drains every delay on this screen;
    // settling is not used because the cart also holds a blinking caret, which
    // never settles.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });
}
