// Writes one still per surface at phone size, for looking at rather than for
// the golden suite: the goldens are 1x and time-independent, these are 2x and
// carry the app's real type and pictures.
//
//   flutter test tool/capture/surfaces_still_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

const Size _phone = Size(390, 844);
const String _out = '/tmp/capture/stills';
final GlobalKey _key = GlobalKey();

Future<void> _loadFonts() async {
  final poppins = FontLoader('Poppins')
    ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
  await poppins.load();

  // Icons are an SDK font, not a bundled asset: without it every Icon renders
  // as an empty square and the still lies about the screen.
  final icons = File(
    '/tmp/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(
        Future<ByteData>.value(
          ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync())),
        ),
      );
    await loader.load();
  }
}

Future<void> _shot(
  WidgetTester tester,
  String name,
  Widget screen, {
  CartModel? cart,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [if (cart != null) cartProvider.overrideWith((ref) => cart)],
      child: MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: _key,
          // Home carries a TextField and no Scaffold of its own; without a
          // Material ancestor it throws instead of rendering.
          child: Scaffold(backgroundColor: OtlobColors.paper, body: screen),
        ),
      ),
    ),
  );
  // Fixed pumps, never pumpAndSettle: a screen with a shimmer or a looping
  // reveal never settles, and the recorder would hang instead of shooting.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
  // Photographs decode off the test clock; without a real async pass after the
  // frames are laid out every picture renders as an empty box.
  for (var i = 0; i < 3; i++) {
    // Photographs are 1200px masters now, so the real decode pass needs longer
    // than it did for the small crops, and the frame is pumped again after it
    // so nothing is captured mid-decode.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.pump(const Duration(milliseconds: 600));
  // toImage only completes in a real async zone; inside the fake clock it
  // waits forever and the recorder hangs instead of failing.
  await tester.runAsync(() async {
    final boundary =
        _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('$_out/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// The same cart and the same two orders for every still that shows one, so
/// the receipt and the list photographed in two shots cannot disagree about a
/// total: they are the same objects.
CartModel _cartWithHistory() {
  // Two orders from two different stores: each order belongs to one store,
  // which is the rule the cart now enforces, so the history has to obey it too.
  return CartModel()
    ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2)
    ..add(Catalog.productById('iced-coffee'))
    ..placeOrder(number: 10246)
    ..add(
      Catalog.productById('vanilla-latte'),
      quantity: 2,
      replaceVendor: true,
    )
    ..add(Catalog.productById('dark-chocolate-mocha'))
    ..placeOrder(number: 10247);
}

void main() {
  setUpAll(() async {
    Directory(_out).createSync(recursive: true);
    await _loadFonts();
  });

  setUp(() {
    // The screenshots are for a phone.
  });

  testWidgets('still: home', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cart = CartModel()
      ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2);
    await _shot(tester, 'home', const HomeScreen(), cart: cart);
  });

  testWidgets('still: profile', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _shot(tester, 'profile', const ProfileScreen());
  });

  testWidgets('still: cart', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _shot(tester, 'cart', const CartScreen());
  });

  testWidgets('still: cart with items', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // One store in the cart, because that is what a cart is now: three
    // Starbucks lines, and the fee below them is one delivery.
    final cart = CartModel()
      ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2)
      ..add(Catalog.productById('iced-coffee'))
      ..add(Catalog.productById('matcha-latte'));
    await _shot(tester, 'cart-full', const CartScreen(), cart: cart);
  });

  testWidgets('still: orders', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _shot(tester, 'orders', const OrdersScreen());
  });

  testWidgets('still: confirmation', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // The order comes from the cart that places it, so the receipt cannot
    // disagree with the list or with the cart: there is one total, computed
    // once.
    final order = _cartWithHistory().placedOrders.first;
    await _shot(tester, 'confirmation', OrderConfirmationScreen(order: order));
  });

  testWidgets('still: orders with history', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _shot(
      tester,
      'orders-list',
      const OrdersScreen(),
      cart: _cartWithHistory(),
    );
  });

  testWidgets('still: notifications', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _shot(tester, 'notifications', const NotificationsScreen());
  });
}
