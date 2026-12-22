import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/fake_auth.dart';
import '../support/fake_orders.dart';

/// An order the account already holds, placed in an earlier session.
Order _stored(String number) {
  return Order(
    number: number,
    placedAt: DateTime(2026, 12, 19, 20, 15),
    status: OrderStatus.processing,
    itemCount: 2,
    deliveryType: 'Express',
    total: 470,
    photos: const <String>[],
    vendor: 'Starbucks',
  );
}

Widget _screen(FakeAuth auth, FakeOrders orders) {
  return ProviderScope(
    overrides: [
      cartProvider.overrideWith((ref) => CartModel()),
      authProvider.overrideWith((ref) => auth),
      // The app's own order: the store is there only once Firebase has
      // answered, and Firebase answers behind the first frame.
      ordersProvider.overrideWith((ref) {
        ref.watch(servicesReadyProvider);
        return AppServices.ready.value ? orders : null;
      }),
    ],
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: const Scaffold(body: OrdersScreen()),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the account history appears when the store answers after the '
      'first frame', (tester) async {
    // Wide enough that a card fits with the test font, which is wider than
    // the Poppins the app ships.
    tester.view.physicalSize = const Size(1600, 3900);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // A cold load: the shell builds every tab at once, and Firebase has not
    // answered yet, so neither the store nor the session exists at that
    // moment. This is the state a reload opens on.
    AppServices.ready.value = false;
    addTearDown(() => AppServices.ready.value = true);

    final orders = FakeOrders()..saved.add(_stored('#10247'));
    final auth = FakeAuth();

    await tester.pumpWidget(_screen(auth, orders));
    await tester.pumpAndSettle();
    expect(find.text('Your orders will live here'), findsOneWidget);

    // Firebase answers: the store is there, and the saved session comes back.
    AppServices.ready.value = true;
    await auth.signInWithEmail(email: 'mostafa@bite.app', password: 'secret');
    await tester.pumpAndSettle();

    // The order placed yesterday is on the account, so the screen has to show
    // it instead of the nothing it drew before the store existed.
    expect(find.text('Your orders will live here'), findsNothing);
    expect(find.textContaining('#10247'), findsOneWidget);
  });
}
