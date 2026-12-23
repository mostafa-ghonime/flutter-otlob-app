// One order, one total.
//
// The cart computes it, the order carries it, the orders list prints it and the
// confirmation receipt prints it. Four surfaces, one number: a receipt that
// disagrees with the list is the kind of thing a person finds in ten seconds
// and never trusts again, so the agreement is a test and not a convention.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/utils/currency.dart';

void main() {
  testWidgets('the cart, the order, the list and the receipt agree', (
    tester,
  ) async {
    // One store, because a cart belongs to one store: two Starbucks lines and
    // a quantity of two on the first.
    final cart = CartModel()
      ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2)
      ..add(Catalog.productById('iced-coffee'));

    final cartTotal = cart.total;
    final order = cart.placeOrder(number: '#10247')!;

    expect(order.total, cartTotal);
    expect(order.itemCount, 3);
    expect(formatEgp(order.total), formatEgp(cartTotal));

    Future<void> pump(Widget screen) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            cartProvider.overrideWith((ref) => cart),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 12, 17, 9, 30),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(body: screen),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
    }

    // The list prints the same number the cart charged.
    await pump(const OrdersScreen());
    expect(find.text(formatEgp(cartTotal)), findsOneWidget);

    // So does the receipt.
    await pump(OrderConfirmationScreen(order: order));
    expect(find.text(formatEgp(cartTotal)), findsOneWidget);
  });
}
