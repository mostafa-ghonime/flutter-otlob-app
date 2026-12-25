import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/screens/orders/order_by_number_screen.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

/// The shop's order date is stamped in UTC, and a person reads their own clock.
///
/// The wire sends "2026-12-24T12:40:36.5497247+00:00". Dart parses that into a
/// UTC DateTime, so printing its fields prints the shop's clock: 12:40 in a
/// Cairo evening that was 14:40. The fix is at the source - the model turns it
/// into the reader's zone when it reads it - and this test holds both ends of
/// that: the model hands back a local DateTime, and the screen prints the local
/// time rather than the shop's.
///
/// The delivery method has the same shape of problem: the order carries the
/// shop's short code ("UPS1"), which is a label for a machine. The readable
/// description and delivery time live on the methods endpoint, so the screen
/// resolves the code against it and keeps the code only as a fallback.
void main() {
  /// The order exactly as the shop sent it on the wire.
  Map<String, Object?> wireOrder({String method = 'UPS1'}) => <String, Object?>{
    'id': 112,
    'buyerEmail': 'qa@example.com',
    'status': 'Pending',
    'orderDate': '2026-12-24T12:40:36.5497247+00:00',
    'deliveryMethod': method,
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
  };

  Future<void> pumpOrder(WidgetTester tester, Map<String, Object?> order) async {
    tester.view.physicalSize = const Size(1600, 3900);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = fixtureStoreApi(orders: <Map<String, Object?>>[order]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiSessionProvider.overrideWith(StubShopSession.new),
          storeApiProvider.overrideWithValue(api),
        ],
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MaterialApp(
              theme: AppTheme.light,
              debugShowCheckedModeBanner: false,
              home: const OrderByNumberScreen(number: '112'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test("the model reads the shop date into the reader's zone", () {
    final order = PlacedOrder.fromJson(wireOrder());
    expect(order, isNotNull);
    expect(order!.placedAt, isNotNull);
    // The instant is the shop's instant: nothing is shifted on the clock.
    expect(order.placedAt!.toUtc(), DateTime.utc(2026, 12, 24, 12, 40, 36, 549, 724));
    // But the value handed to the screens is not a UTC value, so a screen that
    // prints its fields prints the reader's clock.
    expect(order.placedAt!.isUtc, isFalse);
  });

  testWidgets("the order detail prints the reader's time, not the shop's",
      (tester) async {
    await pumpOrder(tester, wireOrder());
    final local = DateTime.utc(2026, 12, 24, 12, 40, 36).toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final shown = '${local.day}/${local.month}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
    expect(find.text(shown), findsOneWidget);
    // When the machine is not on UTC the two strings differ, and the shop's
    // clock must not be the one on the screen.
    if (local.hour != 12 || local.minute != 40) {
      expect(find.text('24/12/2026 12:40'), findsNothing);
    }
  });

  testWidgets("the delivery code resolves to the shop's readable method",
      (tester) async {
    await pumpOrder(tester, wireOrder());
    expect(find.text('Fastest delivery time · 1-2 Days'), findsOneWidget);
    expect(find.text('UPS1'), findsNothing);
  });

  testWidgets('a code the methods endpoint does not know is shown as sent',
      (tester) async {
    await pumpOrder(tester, wireOrder(method: 'ZZ9'));
    expect(find.text('ZZ9'), findsOneWidget);
  });
}
