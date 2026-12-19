// The four screens that fetch, in the two states a fetch can be in while it is
// not showing content: the skeleton while it waits, and the failure with its
// retry. Captured from the built screens, so the sheet is evidence and not a
// drawing of one.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../../test/support/fake_auth.dart';
import '../../test/support/fake_notifications.dart';
import '../../test/support/fake_orders.dart';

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
    AppServices.auth = FakeAuth(
      user: const AppUser(
        uid: 'u1',
        email: 'mostafa@bite.app',
        displayName: 'Mostafa',
      ),
    );
    AppServices.orders = FakeOrders();
    AppServices.notifications = FakeNotifications(const <AppNotification>[]);
    AppServices.ready.value = true;
  });

  tearDown(() => debugForcedStates = null);

  Future<void> still(
    WidgetTester tester,
    String screen,
    Widget widget,
    String state,
    Duration waits,
  ) async {
    debugForcedStates = <String, String>{screen: state};
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          authProvider.overrideWith((ref) => AppServices.auth),
        ],
        child: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MaterialApp(
            theme: AppTheme.light,
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: OtlobColors.paper,
                child: widget is Scaffold ? widget : Scaffold(body: widget),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(waits);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/states/$screen-$state.png')
          .writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('the fetch states', (tester) async {
    Directory('/tmp/states').createSync(recursive: true);
    const waiting = Duration(milliseconds: 120);
    const after = Duration(seconds: 1);
    final product = Catalog.productById('iced-coffee');

    await still(tester, 'home', const HomeScreen(), 'loading', waiting);
    await still(tester, 'home', const HomeScreen(), 'error', after);
    await still(tester, 'product', ProductDetailsScreen(product: product), 'loading', waiting);
    await still(tester, 'product', ProductDetailsScreen(product: product), 'error', after);
    await still(
      tester,
      'restaurant',
      RestaurantDetailsScreen(restaurant: Catalog.restaurants.first),
      'loading',
      waiting,
    );
    await still(
      tester,
      'restaurant',
      RestaurantDetailsScreen(restaurant: Catalog.restaurants.first),
      'error',
      after,
    );
    await still(tester, 'orders', const OrdersScreen(), 'loading', waiting);
    await still(tester, 'orders', const OrdersScreen(), 'error', after);
  });
}
