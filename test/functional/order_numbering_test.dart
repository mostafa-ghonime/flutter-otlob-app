import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/widgets/primary_button.dart';

import '../support/fake_auth.dart';
import '../support/fake_orders.dart';
import '../support/harness.dart';

/// The number on an order belongs to the shop, not to the account.
///
/// It used to be counted from the account's own orders, so the first order of
/// every account was #10246: two customers in one market held one number. This
/// walks the order path twice, as two accounts, against one store, and asks for
/// two numbers. On the old code the second account got the first account's
/// number and this test failed.
void main() {
  late FakeOrders orders;

  setUp(() {
    orders = FakeOrders();
    AppServices.orders = orders;
    AppServices.ready.value = true;
  });

  tearDown(() {
    AppServices.orders = null;
    AppServices.auth = null;
  });

  Future<void> placeAnOrderAs(
    WidgetTester tester,
    String account, {
    required String expected,
  }) async {
    AppServices.auth = FakeAuth(
      user: AppUser(uid: account, email: '$account@example.com'),
    );
    // A fresh tree per account: the screen is a const widget, so pumping the
    // next one over the last would update the scope in place and leave the
    // previous cart's listeners on screen.
    await tester.pumpWidget(const SizedBox.shrink());
    final cart = await pumpScreen(
      tester,
      const CartScreen(),
      cart: designCart(),
    );
    await tester.tap(find.widgetWithText(PrimaryButton, 'Place order'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderConfirmationScreen), findsOneWidget);
    expect(find.textContaining(expected), findsWidgets);
    // The session's copy carries the shop's number too, or the orders screen
    // would draw this order twice: once from the session, once from the account.
    expect(cart.placedOrders.single.number, expected);
    // And the account's copy is the one that was written.
    expect(orders.saved.first.number, expected);
  }

  testWidgets('two accounts placing their first order get two numbers', (
    tester,
  ) async {
    await placeAnOrderAs(tester, 'account-one', expected: '#10247');
    await placeAnOrderAs(tester, 'account-two', expected: '#10248');
  });
}
