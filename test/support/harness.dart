import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/app.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/theme/app_theme.dart';

/// Gives the test a tall phone sized surface so long pages build fully.
void useTallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 3900);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// A cart holding the two lines the design draws. A real account starts empty,
/// so a test that needs the design's two lines asks for them explicitly.
CartModel designCart() {
  final CartModel cart = CartModel();
  cart.add(Catalog.productById('double-caramel-frappuccino'), quantity: 2);
  cart.add(Catalog.productById('on-the-run-macchiato'), quantity: 2);
  return cart;
}

/// Wraps a screen in the theme and the cart scope it expects.
Widget wrapScreen(Widget screen, {CartModel? cart}) {
  return CartScope(
    cart: cart ?? CartModel(),
    child: MaterialApp(
      theme: AppTheme.light,
      // Tab bodies live inside the shell's Scaffold in the app; the tests
      // provide one so a body can be pumped on its own.
      home: Scaffold(backgroundColor: Colors.transparent, body: screen),
    ),
  );
}

/// Pumps a screen and lets the fake loading timers finish.
Future<CartModel> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  CartModel? cart,
}) async {
  useTallPhone(tester);
  final CartModel model = cart ?? CartModel();
  await tester.pumpWidget(wrapScreen(screen, cart: model));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
  return model;
}
