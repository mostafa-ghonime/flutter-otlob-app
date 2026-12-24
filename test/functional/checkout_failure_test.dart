import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/store_api.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/screens/cart/server_cart.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/primary_button.dart';

import '../support/harness.dart';

/// A refused order is not an order.
///
/// The shop is the only place an order is written now, and it can say no. When
/// it does, the cart keeps its lines, no receipt is claimed, and the sentence
/// sits on the screen rather than behind a dialog the person never sees.
void main() {
  Widget app(StoreApiOverride api) => ProviderScope(
    overrides: [
      apiSessionProvider.overrideWith(StubShopSession.new),
      storeApiProvider.overrideWithValue(api()),
      // The address the order is sent to, already loaded: the screen reads it
      // rather than waiting, and a test that waited would be testing the wait.
      addressProvider.overrideWith((ref) async => const PostalAddress(
        firstName: 'Mostafa',
        lastName: 'Ghonime',
        street: '1 Test Street',
        city: 'Giza',
        country: 'Egypt',
      )),
    ],
    child: MaterialApp(theme: AppTheme.light, home: const Scaffold(body: ServerCart())),
  );

  testWidgets('a refused order keeps the cart and never claims a receipt', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app(() => fixtureStoreApi(
      refuseOrders: true,
      basketLines: <Map<String, Object?>>[
        <String, Object?>{'id': 9, 'productName': 'Blueberry Cheesecake', 'price': 15.0, 'category': 'Cake', 'brand': 'Starbucks', 'quantity': 2},
      ],
    )));
    await tester.pumpAndSettle();
    // The address is a future the screen reads rather than awaits, so the
    // test resolves it before pressing the button, the way a person who has
    // waited a moment would have it.
    await tester.runAsync(
      () => ProviderScope.containerOf(tester.element(find.byType(ServerCart)))
          .read(addressProvider.future),
    );
    await tester.pumpAndSettle();

    // The shop holds the line before the attempt.
    expect(find.text('Blueberry Cheesecake'), findsOneWidget);

    await tester.tap(find.text('1-2 Days · 10 EGP'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrimaryButton, 'Place order'));
    await tester.pumpAndSettle();

    // No receipt for an order the shop refused.
    expect(find.textContaining('Order '), findsNothing);
    // The line is still there, at the quantity it had.
    expect(find.text('Blueberry Cheesecake'), findsOneWidget);
    // And the person is told, on the screen they are on.
    expect(find.textContaining('refused'), findsOneWidget);
  });

  testWidgets('the same order goes through when the shop takes it', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app(() => fixtureStoreApi(
      basketLines: <Map<String, Object?>>[
        <String, Object?>{'id': 9, 'productName': 'Blueberry Cheesecake', 'price': 15.0, 'category': 'Cake', 'brand': 'Starbucks', 'quantity': 2},
      ],
    )));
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

    expect(find.textContaining('Order 200'), findsOneWidget);
    expect(find.text('See my orders'), findsOneWidget);
  });
}

typedef StoreApiOverride = StoreApi Function();
