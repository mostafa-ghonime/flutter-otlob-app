import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/screens/orders/order_by_number_screen.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

/// The order as the shop sends it, drawn by the screen the app uses.
///
/// A golden, not a capture: the shop is stubbed here, so what it proves is the
/// presentation - the date in the reader's zone, the delivery method in the
/// shop's own words instead of its code, and every money row the record
/// carries. The live wire is proved by the frames of order #112 on the built
/// app.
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

  testWidgets("the order detail speaks the shop record in the reader's words",
      (tester) async {
    tester.view.physicalSize = const Size(860, 1864);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final api = fixtureStoreApi(orders: <Map<String, Object?>>[
      <String, Object?>{
        'id': 112,
        'buyerEmail': 'qa@example.com',
        'status': 'Pending',
        // A local stamp, not the wire's UTC one: a golden is pixels, and the
        // pixels must be the same on a build machine in UTC and a phone in
        // Cairo. The conversion from the shop's UTC is proved by
        // test/functional/order_wire_time_test.dart, which asks the model for
        // the reader's zone instead of trusting an image.
        'orderDate': '2026-12-24T14:40:36.000',
        'deliveryMethod': 'UPS1',
        'deliveryCost': 10.0,
        'subTotal': 30.0,
        'total': 40.0,
        'shippingAddress': <String, Object?>{
          'firstName': 'Mostafa',
          'lastName': 'Ghonime',
          'street': '1 Test Street',
          'city': 'Giza',
          'country': 'Egypt',
        },
        'items': <Map<String, Object?>>[
          <String, Object?>{
            'id': 1,
            'productId': 9,
            'productName': 'Blueberry Cheesecake',
            'pictureUrl': null,
            'quantity': 2,
            'price': 15.0,
          },
        ],
      },
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiSessionProvider.overrideWith(StubShopSession.new),
          storeApiProvider.overrideWithValue(api),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const OrderByNumberScreen(number: '112'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/order-detail.png'),
    );
  });
}
