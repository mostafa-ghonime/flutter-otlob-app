import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/theme/app_theme.dart';

/// The confirmation as a person meets it after paying, with an order in hand.
///
/// There was no golden for this state, which is how the screen shipped with the
/// heading, the sentence and the way back to shopping missing: the only
/// confirmation drawn was the empty one. This records the state that matters.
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

void main() {
  setUpAll(() async {
    await _loadPoppins();
    await _loadIcons();
  });

  testWidgets('the confirmation with an order in hand', (tester) async {
    tester.view.physicalSize = const Size(860, 1864);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: OrderConfirmationScreen(
            order: Order(
              number: '115',
              placedAt: DateTime(2026, 12, 25, 14, 40),
              status: OrderStatus.placed,
              itemCount: 1,
              deliveryType: '',
              total: 122,
              photos: const <String>[],
              vendor: 'Caribou',
              items: const <OrderItem>[
                OrderItem(name: 'Caribou Mocha', quantity: 1, price: 112),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Order placed'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/confirmation.png'),
    );
  });
}
