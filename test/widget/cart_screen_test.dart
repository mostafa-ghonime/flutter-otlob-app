import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/widgets/qty_stepper.dart';

import '../support/harness.dart';

void main() {
  testWidgets('draws the two lines from the design with the right totals', (
    tester,
  ) async {
    await pumpScreen(tester, const CartScreen(), cart: designCart());

    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('4 items · 905 EGP'), findsOneWidget);
    expect(find.text('880 EGP'), findsOneWidget);
    expect(find.text('25 EGP'), findsOneWidget);
    expect(find.text('905 EGP'), findsWidgets);
  });

  testWidgets('an empty cart shows the empty state', (tester) async {
    await pumpScreen(tester, const CartScreen());

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Start an order'), findsOneWidget);
  });

  testWidgets('the stepper changes the quantity and the totals follow', (
    tester,
  ) async {
    final cart = await pumpScreen(
      tester,
      const CartScreen(),
      cart: designCart(),
    );

    await tester.tap(find.bySemanticsLabel('Increase quantity').first);
    await tester.pumpAndSettle();

    expect(cart.itemCount, 5);
    expect(find.text('5 items · 1105 EGP'), findsOneWidget);
  });

  testWidgets("the cart draws the frame's 36 stepper circles", (tester) async {
    await pumpScreen(tester, const CartScreen(), cart: designCart());

    final steppers = find.byType(QtyStepper);
    expect(steppers, findsWidgets);
    for (final stepper in tester.widgetList<QtyStepper>(steppers)) {
      expect(stepper.diameter, 36);
    }
    expect(
      tester.getSize(find.bySemanticsLabel('Decrease quantity').first).width,
      36,
    );
  });
}
