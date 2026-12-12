import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/state/cart_model.dart';

import '../support/harness.dart';

void main() {
  testWidgets('draws the two lines from the design with the right totals',
      (WidgetTester tester) async {
    await pumpScreen(tester, const CartScreen(), cart: CartModel());

    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('3 items · EGP 665'), findsOneWidget);
    expect(find.text('EGP 640'), findsOneWidget);
    expect(find.text('EGP 25'), findsOneWidget);
    expect(find.text('EGP 665'), findsWidgets);
  });

  testWidgets('an empty cart shows the empty state', (WidgetTester tester) async {
    await pumpScreen(tester, const CartScreen());

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Start an order'), findsOneWidget);
  });

  testWidgets('the stepper changes the quantity and the totals follow',
      (WidgetTester tester) async {
    final CartModel cart = await pumpScreen(tester, const CartScreen(), cart: CartModel());

    await tester.tap(find.bySemanticsLabel('Increase quantity').first);
    await tester.pumpAndSettle();

    expect(cart.itemCount, 4);
    expect(find.text('4 items · EGP 905'), findsOneWidget);
  });
}
