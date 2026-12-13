import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/widgets/option_group_view.dart';

import '../support/harness.dart';

void main() {
  testWidgets('choosing a larger size raises the price', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      ProductDetailsScreen(product: Catalog.productById('double-truffle-burger')),
    );

    expect(find.text('180 EGP'), findsWidgets);
    expect(find.text('Choose your spice level'), findsOneWidget);
    expect(find.text('Choose your size'), findsOneWidget);

    await tester.tap(find.text('Triple Patty Beast'));
    await tester.pumpAndSettle();

    expect(find.text('235 EGP'), findsWidgets);
  });

  testWidgets('the last option scrolls clear of the bottom bar', (WidgetTester tester) async {
    await pumpScreen(
      tester,
      ProductDetailsScreen(product: Catalog.productById('double-truffle-burger')),
    );

    await tester.scrollUntilVisible(
      find.text('Triple Patty Beast'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final Rect lastOption = tester.getRect(find.text('Triple Patty Beast'));
    final Rect bar = tester.getRect(find.text('Add to cart'));

    expect(lastOption.bottom, lessThan(bar.top));
  });

  testWidgets('adding to cart carries the chosen options', (WidgetTester tester) async {
    final CartModel cart = await pumpScreen(
      tester,
      ProductDetailsScreen(product: Catalog.productById('double-truffle-burger')),
    );

    // 'Spicy' appears twice: the option chip and the product's own tag. Tap
    // the chip inside the option group.
    await tester.tap(find.descendant(
      of: find.byType(OptionGroupView),
      matching: find.text('Spicy'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to cart'));
    await tester.pumpAndSettle();
    // The add runs a short animation before it settles; let its timer finish.
    await tester.pump(const Duration(milliseconds: 700));

    expect(cart.lineCount, 1);
    expect(cart.lines.first.unitPrice, 185);
    expect(cart.lines.first.optionsLabel, 'Spicy · Double Patty (Original)');
  });
}
