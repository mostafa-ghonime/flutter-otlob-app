import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/widgets/product_card.dart';

import '../support/harness.dart';

void main() {
  testWidgets('shows the loading skeleton, then the catalog', (WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(wrapScreen(const HomeScreen()));
    expect(find.byType(ProductCard), findsNothing);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to order'), findsOneWidget);
    expect(find.text('Popular right now'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(6));
  });

  testWidgets('the add button puts a product in the cart', (WidgetTester tester) async {
    final CartModel cart = await pumpScreen(tester, const HomeScreen());

    await tester.tap(find.bySemanticsLabel(RegExp('Add .* to cart')).first);
    await tester.pumpAndSettle();

    expect(cart.itemCount, 1);
  });

  testWidgets('searching filters the grid and shows an empty state', (WidgetTester tester) async {
    await pumpScreen(tester, const HomeScreen());

    await tester.enterText(find.byType(TextField).first, 'matcha');
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsNothing);
    expect(find.text('Nothing matches "zzz"'), findsOneWidget);
  });
}
