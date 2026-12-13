import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/widgets/qty_stepper.dart';

import '../support/harness.dart';

void main() {
  testWidgets('draws the two lines from the design with the right totals',
      (WidgetTester tester) async {
    await pumpScreen(tester, const CartScreen(), cart: designCart());

    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('2 items · 665 EGP'), findsOneWidget);
    expect(find.text('640 EGP'), findsOneWidget);
    expect(find.text('25 EGP'), findsOneWidget);
    expect(find.text('665 EGP'), findsWidgets);
  });

  testWidgets('an empty cart shows the empty state', (WidgetTester tester) async {
    await pumpScreen(tester, const CartScreen());

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Start an order'), findsOneWidget);
  });

  testWidgets('the stepper changes the quantity and the totals follow',
      (WidgetTester tester) async {
    final CartModel cart = await pumpScreen(tester, const CartScreen(), cart: designCart());

    await tester.tap(find.bySemanticsLabel('Increase quantity').first);
    await tester.pumpAndSettle();

    expect(cart.itemCount, 5);
    expect(find.text('2 items · 865 EGP'), findsOneWidget);
  });

  testWidgets('the cart draws the frame\'s 36 stepper circles',
      (WidgetTester tester) async {
    await pumpScreen(tester, const CartScreen(), cart: designCart());

    final Finder steppers = find.byType(QtyStepper);
    expect(steppers, findsWidgets);
    for (final QtyStepper stepper in tester.widgetList<QtyStepper>(steppers)) {
      expect(stepper.diameter, 36);
    }
    expect(tester.getSize(find.bySemanticsLabel('Decrease quantity').first).width, 36);
  });
}
