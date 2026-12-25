import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/qty_stepper.dart';

import '../support/harness.dart';

void main() {
  testWidgets('draws the two lines from the design with the right subtotal', (
    tester,
  ) async {
    await pumpScreen(tester, const CartScreen(), cart: designCart());

    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('4 items · 880 EGP'), findsOneWidget);
    // The subtotal is the lines' own sum. The delivery fee is the shop's to
    // send and is chosen at the checkout, so the cart says so and prints no
    // total: the 25 it used to draw was the app's own number, and no shop
    // method costs 25.
    expect(find.text('880 EGP'), findsOneWidget);
    expect(find.text('At checkout'), findsOneWidget);
    expect(find.text('25 EGP'), findsNothing);
  });

  testWidgets('an empty cart is the stage, not a paragraph', (tester) async {
    await pumpScreen(tester, const CartScreen());

    // The empty state is the tile language applied to a screen: the cart's own
    // mark on a tint, a headline, and one action. It used to be a centred line
    // of text with a text button, so the test now holds the mark as well as
    // the words.
    expect(find.byType(NavMark), findsOneWidget);
    expect(find.text('Nothing in it yet'), findsOneWidget);
    expect(find.text('Browse the menu'), findsOneWidget);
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
    expect(find.text('5 items · 1080 EGP'), findsOneWidget);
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
