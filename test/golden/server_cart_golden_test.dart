import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/basket_models.dart';
import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/screens/cart/server_cart.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

/// The cart as a customer reads it, drawn from the same widget the app uses.
///
/// This is a golden, not a capture: the basket and the delivery methods are
/// stubbed here, so what it proves is the presentation - the total row ending
/// the sum, the delivery chips in the shop's words, and Empty the basket out
/// of the thumb's way. The live behaviour of the same screen is proved by the
/// frame of the shop's own basket with its own 40 EGP total.
Future<void> _loadIcons() async {
  final FontLoader loader = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await loader.load();
}

Future<void> _loadPoppins() async {
  for (final String weight in <String>['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final FontLoader loader = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
    await loader.load();
  }
}

const CustomerBasket _basket = CustomerBasket(
  id: 'basket-1',
  lines: <BasketLine>[
    BasketLine(productId: 9, name: 'Blueberry Cheesecake', price: 15, quantity: 2, brand: 'Starbucks', category: 'Cake'),
  ],
);

const List<DeliveryMethod> _methods = <DeliveryMethod>[
  DeliveryMethod(id: 1, shortName: 'UPS1', description: 'Fastest delivery time', cost: 10, deliveryTime: '1-2 Days'),
  DeliveryMethod(id: 2, shortName: 'UPS2', description: 'Get it within 5 days', cost: 5, deliveryTime: '3-5 Days'),
];

Widget _app() => ProviderScope(
  overrides: [
    apiSessionProvider.overrideWith(_StubSession.new),
    basketProvider.overrideWith((ref) async => _basket),
    deliveryMethodsProvider.overrideWith((ref) async => _methods),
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
    debugShowCheckedModeBanner: false,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: const Scaffold(backgroundColor: Color(0xFFF7F3EC), body: ServerCart()),
  ),
);

class _StubSession extends ApiSession {
  @override
  AccountUser? build() => const AccountUser(displayName: 'Mostafa Ghonime', email: 'a@b.c', token: 'stub');
}

void main() {
  setUpAll(() async {
    await _loadPoppins();
    await _loadIcons();
  });

  testWidgets('the cart ends its sum in the total, and the chips say how it delivers', (tester) async {
    tester.view.physicalSize = const Size(860, 1864);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // The method is chosen the way a person chooses it: a tap on the chip.
    await tester.tap(find.textContaining('1-2 Days').first);
    await tester.pumpAndSettle();

    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('40 EGP'), findsWidgets);
    expect(find.textContaining('UPS1'), findsNothing, reason: 'the chips speak the shop words, not its codes');
    expect(find.text('Empty the basket'), findsOneWidget);

    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/server-cart.png'));
  });
}
