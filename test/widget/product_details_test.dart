import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/state/cart_model.dart';

import '../support/harness.dart';

void main() {
  testWidgets('choosing a larger size raises the price', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      ProductDetailsScreen(product: Catalog.productById('double-truffle-burger')),
    );

    expect(find.text('EGP 180'), findsWidgets);
    expect(find.text('Choose your spice level'), findsOneWidget);
    expect(find.text('Choose your size'), findsOneWidget);

    await tester.tap(find.text('Triple Patty Beast'));
    await tester.pumpAndSettle();

    expect(find.text('EGP 235'), findsWidgets);
  });

  testWidgets('adding to cart carries the chosen options', (WidgetTester tester) async {
    final CartModel cart = await pumpScreen(
      tester,
      ProductDetailsScreen(product: Catalog.productById('double-truffle-burger')),
    );

    await tester.tap(find.text('Spicy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to cart'));
    await tester.pumpAndSettle();

    expect(cart.lineCount, 1);
    expect(cart.lines.first.unitPrice, 185);
    expect(cart.lines.first.optionsLabel, 'Spicy · Double Patty');
  });
}
