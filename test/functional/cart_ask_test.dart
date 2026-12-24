import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/state/cart_actions.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';


/// The cart belongs to one store, and the app asks before it takes the first
/// one's food away.
///
/// This is the rule a customer feels: one order comes from one store, which is
/// what makes the delivery fee and the receipt true. Every screen adds through
/// addProductToCart, so the rule is tested where they all meet rather than on
/// one screen's copy of it.
void main() {
  late CartModel cart;

  Widget harness(Future<void> Function(BuildContext, WidgetRef) onAdd) =>
      ProviderScope(
        overrides: [cartProvider.overrideWith((ref) => cart)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => onAdd(context, ref),
                child: const Text('Add the other store'),
              ),
            ),
          ),
        ),
      );

  setUp(() {
    cart = CartModel()..add(Catalog.menuFor('burger-house').first);
  });

  testWidgets('a foreign dish asks first and claims nothing until answered', (tester) async {
    final other = Catalog.menuFor('luigis-oven').first;
    final before = (cart.itemCount, cart.subtotal);
    await tester.pumpWidget(
      harness((context, ref) => addProductToCart(context, ref, other)),
    );

    await tester.tap(find.text('Add the other store'));
    await tester.pumpAndSettle();

    // The question is up, and the cart behind it has not moved.
    expect(find.text('Start a new cart?'), findsOneWidget);
    expect(cart.itemCount, before.$1);
    expect(cart.subtotal, before.$2);

    // Keeping the cart puts everything back exactly where it was.
    await tester.tap(find.text('Keep my cart'));
    await tester.pumpAndSettle();
    expect(find.text('Start a new cart?'), findsNothing);
    expect(cart.vendor, isNot(other.brand));
    expect(cart.itemCount, before.$1);
    expect(cart.subtotal, before.$2);
  });

  testWidgets('answering start new cart is the only way the cart changes', (tester) async {
    final other = Catalog.menuFor('luigis-oven').first;
    await tester.pumpWidget(
      harness((context, ref) => addProductToCart(context, ref, other)),
    );

    await tester.tap(find.text('Add the other store'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start new cart'));
    await tester.pumpAndSettle();

    // One store's food, the new one, and nothing of the old cart left behind.
    expect(cart.vendor, other.brand);
    expect(cart.itemCount, 1);
    expect(cart.lines.every((line) => line.product.brand == other.brand), isTrue);
  });
}
