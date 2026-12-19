// The app with no network: what it says, and that every screen still works on
// the bundled catalogue. Firebase is absent exactly as it is on a cold start
// with no connection, so nothing here is simulated beyond that.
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
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/services_banner.dart';

import '../../test/support/harness.dart';

void main() {
  setUpAll(() async {
    final poppins = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
    await poppins.load();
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
  });

  setUp(() {
    // Exactly the state a cold start with no connection leaves behind.
    AppServices.auth = null;
    AppServices.orders = null;
    AppServices.notifications = null;
    AppServices.profile = null;
    AppServices.ready.value = true;
  });

  Future<void> still(
    WidgetTester tester,
    String name,
    Widget screen, {
    CartModel? cart,
    Duration wait = const Duration(milliseconds: 2200),
  }) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Directory('/tmp/offline').createSync(recursive: true);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => cart ?? CartModel()),
          authProvider.overrideWith((ref) => AppServices.auth),
        ],
        child: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MaterialApp(
            theme: AppTheme.light,
            debugShowCheckedModeBanner: false,
            builder: (context, child) =>
                ServicesBanner(child: child ?? const SizedBox.shrink()),
            home: ColoredBox(
              color: OtlobColors.paper,
              child: screen is Scaffold ? screen : Scaffold(body: screen),
            ),
          ),
        ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(wait);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // The list is built after the fetch resolves, so its entrance starts on
    // the frame after that; give it the time a reader would.
    await tester.pump(const Duration(milliseconds: 900));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/offline/$name.png').writeAsBytesSync(
        data!.buffer.asUint8List(),
      );
    });
  }

  testWidgets('the screens with no network', (tester) async {
    await still(tester, 'home', const HomeScreen());
    await still(tester, 'explore', const ExploreScreen());
    await still(
      tester,
      'product',
      ProductDetailsScreen(product: Catalog.productById('iced-coffee')),
    );
    await still(tester, 'cart', const CartScreen(), cart: designCart());
    await still(tester, 'orders', const OrdersScreen());
  });
}
