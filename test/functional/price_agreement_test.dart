import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/screens/brand/brand_menu_screen.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/product_card.dart';

import '../support/harness.dart';

/// The price the menu shows for a dish is the price the basket charges for it.
///
/// Two screens, one number: the card draws what the shop's product carries, and
/// the basket charges what the shop's basket line carries. When those two drift,
/// a customer is quoted one price and charged another - the worst thing an
/// ordering app can do quietly.
void main() {
  testWidgets('the menu price and the basket price are the same number', (tester) async {
    useTallPhone(tester);
    final store = fixtureStoreApi();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogApiProvider.overrideWithValue(fixtureCatalogApi()),
          storeApiProvider.overrideWithValue(store),
          apiSessionProvider.overrideWith(StubShopSession.new),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const BrandMenuScreen(brandId: 1, brandName: 'Starbucks'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // What the card says the dish costs.
    final card = find.byType(ProductCard).first;
    expect(card, findsOneWidget);
    final shown = tester
        .widgetList<Text>(find.descendant(of: card, matching: find.byType(Text)))
        .map((text) => text.data ?? '')
        .where((text) => RegExp(r'^\d+(\.\d+)?$').hasMatch(text))
        .map(double.parse)
        .toList();
    expect(shown, isNotEmpty, reason: 'the card quotes a price');

    // Add it, the way a person does: the card's own control.
    final add = find.descendant(of: card, matching: find.byIcon(Icons.add_rounded));
    await tester.tap(add);
    await tester.pumpAndSettle();

    // What the shop's basket now charges.
    final basket = await ProviderScope.containerOf(
      tester.element(find.byType(BrandMenuScreen)),
    ).read(basketProvider.future);
    expect(basket.lines, hasLength(1));
    final line = basket.lines.single;
    expect(
      shown,
      contains(line.price),
      reason: 'the basket charges what the card quoted',
    );
    expect(basket.subtotal, line.price * line.quantity);
  });
}
