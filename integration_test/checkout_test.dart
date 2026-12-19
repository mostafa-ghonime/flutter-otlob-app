import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/main.dart' as app;
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/product_card.dart';

/// A real run, in a real browser engine, with the real gesture pipeline.
///
/// The widget tests cannot settle whether a tap that lands on the button is
/// delivered to it, because they run on a binding the app does not run on.
/// This does: Chrome, the actual app, the actual pointer events.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a person can place an order', (tester) async {
    app.main();
    await tester.pump(const Duration(milliseconds: 500));

    // Splash, then the introduction on a browser that has never run the app.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 700));
    if (find.text('Skip').evaluate().isNotEmpty) {
      await tester.tap(find.text('Skip'));
      await tester.pump(const Duration(milliseconds: 700));
    }

    // No Firebase in this environment, so the login's offline path goes home.
    if (find.text('Log in').evaluate().isNotEmpty) {
      await tester.tap(find.text('Log in'));
      await tester.pump(const Duration(milliseconds: 700));
    }

    expect(find.byType(ProductCard), findsWidgets);
    await tester.tap(find.byType(ProductCard).first);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.text('Add to cart'));
    await tester.pump(const Duration(milliseconds: 700));

    // Back to the tabs, then the cart through the bar a person uses.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.text('Cart').last);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(CartScreen), findsOneWidget);

    // The tap that matters, with a real pointer.
    await tester.tap(find.widgetWithText(PrimaryButton, 'Place order'));
    await tester.pump(const Duration(milliseconds: 700));

    expect(
      find.byType(OrderConfirmationScreen),
      findsOneWidget,
      reason: 'a real tap on Place order has to place the order',
    );
  });
}
