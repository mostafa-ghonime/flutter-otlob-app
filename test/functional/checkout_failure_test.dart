import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';
import '../support/fake_notifications.dart';
import '../support/fake_orders.dart';
import '../support/harness.dart';

/// A refused order is not an order.
///
/// When the account's store refuses the write, the app used to show the
/// confirmation anyway, leading with "Order placed" for something that existed
/// only in memory, and the cart was already gone. Nothing was placed: the cart
/// stays, the confirmation screen is never shown, and the sentence sits above
/// the button that failed.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppServices.auth = FakeAuth(
      user: const AppUser(uid: 'u1', email: 'u1@example.com'),
    );
    AppServices.notifications = FakeNotifications(const <AppNotification>[]);
    AppServices.ready.value = true;
  });

  tearDown(() {
    AppServices.orders = null;
    AppServices.auth = null;
    AppServices.notifications = null;
  });

  testWidgets('a refused order keeps the cart and never claims a receipt', (
    tester,
  ) async {
    AppServices.orders = FakeOrders(failSave: true);
    final cart = await pumpScreen(
      tester,
      const CartScreen(),
      cart: designCart(),
    );
    final linesBefore = cart.lines.length;
    final totalBefore = cart.total;

    await tester.tap(find.widgetWithText(PrimaryButton, 'Place order'));
    await tester.pumpAndSettle();

    // No receipt for an order that was refused.
    expect(find.byType(OrderConfirmationScreen), findsNothing);
    // The cart is exactly where it was.
    expect(cart.lines.length, linesBefore);
    expect(cart.total, totalBefore);
    // And the person is told, next to the button they pressed.
    expect(
      find.textContaining('could not be confirmed'),
      findsOneWidget,
    );
    expect(find.textContaining('nothing was charged'), findsOneWidget);
    // The store was asked and refused; it holds no order.
    expect((AppServices.orders! as FakeOrders).saved, isEmpty);
  });

  testWidgets('the same cart goes through when the store answers', (
    tester,
  ) async {
    AppServices.orders = FakeOrders();
    await pumpScreen(tester, const CartScreen(), cart: designCart());

    await tester.tap(find.widgetWithText(PrimaryButton, 'Place order'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderConfirmationScreen), findsOneWidget);
    expect(find.textContaining('could not be confirmed'), findsNothing);
  });
}
