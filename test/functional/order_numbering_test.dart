import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/screens/cart/server_cart.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/primary_button.dart';

import '../support/harness.dart';

/// The number on an order belongs to the shop, not to the account.
///
/// It used to be counted from the account's own orders, so the first order of
/// every account was #10246: two customers in one market held one number. The
/// shop issues the number now, and the app shows the one it was given. This
/// walks the order path twice, as two accounts, against one shop, and asks for
/// the two numbers the shop handed out.
void main() {
  Future<void> placeAnOrderAs(WidgetTester tester, int shopNumber) async {
    final api = fixtureStoreApi(
      nextOrderId: shopNumber,
      basketLines: <Map<String, Object?>>[
        <String, Object?>{
          'id': 9,
          'productName': 'Blueberry Cheesecake',
          'price': 15.0,
          'category': 'Cake',
          'brand': 'Starbucks',
          'quantity': 2,
        },
      ],
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiSessionProvider.overrideWith(StubShopSession.new),
          storeApiProvider.overrideWithValue(api),
          addressProvider.overrideWith((ref) async => const PostalAddress(
            firstName: 'Mostafa',
            lastName: 'Ghonime',
            street: '1 Test Street',
            city: 'Giza',
            country: 'Egypt',
          )),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: ServerCart()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => ProviderScope.containerOf(tester.element(find.byType(ServerCart)))
          .read(addressProvider.future),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1-2 Days · 10 EGP'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrimaryButton, 'Place order'));
    await tester.pumpAndSettle();

    // The number the shop issued is the one on the receipt. The receipt draws
    // its label and its value as two rows now, so the number is asserted on
    // its own rather than inside one string.
    expect(find.text('$shopNumber'), findsOneWidget);
    expect(find.text('Order placed'), findsOneWidget);
  }

  testWidgets('two accounts placing their first order get two numbers', (tester) async {
    useTallPhone(tester);
    await placeAnOrderAs(tester, 103);
    await placeAnOrderAs(tester, 104);
  });
}
