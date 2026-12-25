import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/screens/cart/server_cart.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/primary_button.dart';

import '../support/harness.dart';

/// The screen a person meets first after paying says what happened.
///
/// After the shop took an order this was a receipt on its own: a number, a
/// status, the lines, a total and one button, with a spacer holding the rest of
/// the page empty. The heading, the sentence naming the order and the store,
/// and the way back to shopping were all missing - not hidden, simply not
/// there. This walks the order through the shop and reads the confirmation.
void main() {
  Future<void> placeOrder(WidgetTester tester) async {
    final api = fixtureStoreApi(
      nextOrderId: 115,
      basketLines: <Map<String, Object?>>[
        <String, Object?>{
          'id': 9,
          'productName': 'Caribou Mocha',
          'price': 112.0,
          'category': 'Coffee',
          'brand': 'Caribou',
          'quantity': 1,
        },
      ],
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiSessionProvider.overrideWith(StubShopSession.new),
          storeApiProvider.overrideWithValue(api),
          addressProvider.overrideWith((ref) async => const PostalAddress(
            firstName: 'Mostafa',
            lastName: 'Ghonime',
            street: '1 Test Street',
            city: 'Giza',
            country: 'Egypt',
          )),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: GoRouter(
            initialLocation: '/cart',
            routes: <RouteBase>[
              GoRoute(path: '/cart', builder: (_, _) => const Scaffold(body: ServerCart())),
              GoRoute(
                path: '/home',
                builder: (_, _) => const Scaffold(body: Text('the home screen')),
              ),
              GoRoute(
                path: '/orders',
                builder: (_, _) => const Scaffold(body: Text('the orders list')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => ProviderScope.containerOf(tester.element(find.byType(ServerCart)))
          .read(addressProvider.future),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('1-2 Days · 10 EGP'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrimaryButton, 'Place order'));
    await tester.pumpAndSettle();
  }

  testWidgets('the confirmation carries the heading, the sentence, the receipt '
      'and both ways out', (tester) async {
    useTallPhone(tester);
    await placeOrder(tester);

    expect(find.text('Order placed'), findsOneWidget);
    expect(
      find.text('Order 115 is with Caribou. You can follow it from your orders.'),
      findsOneWidget,
    );
    expect(find.text('115'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Caribou Mocha'), findsOneWidget);
    // The receipt adds up on screen the way the shop's record does: the lines,
    // then the delivery the order carries with the method's words on it, then
    // the total it charged.
    expect(find.text('Subtotal'), findsOneWidget);
    // The line and the subtotal are the same money, so it appears twice: that
    // is the receipt adding up rather than a total appearing from nowhere.
    expect(find.text('112 EGP'), findsNWidgets(2));
    expect(find.text('Delivery'), findsOneWidget);
    expect(find.text('Fastest delivery time · 1-2 Days'), findsOneWidget);
    expect(find.text('10 EGP'), findsOneWidget);
    expect(find.text('122 EGP'), findsOneWidget);
    expect(find.widgetWithText(PrimaryButton, 'See my orders'), findsOneWidget);
    expect(find.widgetWithText(PrimaryButton, 'Keep shopping'), findsOneWidget);
  });

  testWidgets('Keep shopping goes home', (tester) async {
    useTallPhone(tester);
    await placeOrder(tester);
    await tester.tap(find.widgetWithText(PrimaryButton, 'Keep shopping'));
    await tester.pumpAndSettle();
    expect(find.text('the home screen'), findsOneWidget);
  });

  testWidgets('See my orders goes to the orders list', (tester) async {
    useTallPhone(tester);
    await placeOrder(tester);
    await tester.tap(find.widgetWithText(PrimaryButton, 'See my orders'));
    await tester.pumpAndSettle();
    expect(find.text('the orders list'), findsOneWidget);
  });
}
