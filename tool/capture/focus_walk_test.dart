// Every screen, walked with the Tab key: each stop is written out so the ring
// can be looked at rather than trusted. The unfocused frame is written first,
// so the ring at a stop is exactly the coral that was not there before.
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
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/orders/order_tracking_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/screens/profile/addresses_screen.dart';
import 'package:otlob_app/screens/profile/help_support_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/screens/restaurants/restaurants_screen.dart';
import 'package:otlob_app/screens/splash/splash_screen.dart';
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

  final cart = CartModel()
    ..add(Catalog.productById('vanilla-latte'), quantity: 2)
    ..add(Catalog.productById('maki-rolls'), quantity: 1);
  final order = cart.placeOrder(number: 10247)!;

  setUp(() {
    AppServices.auth = FakeAuth(
      user: const AppUser(
        uid: 'u1',
        email: 'mostafa@bite.app',
        displayName: 'Mostafa',
      ),
    );
    AppServices.orders = FakeOrders();
    AppServices.notifications = FakeNotifications(<AppNotification>[
      AppNotification(
        id: 'n1',
        title: 'Order #10247 is being prepared',
        body: 'The kitchen has your order and has started on it.',
        at: DateTime(2026, 12, 18, 12),
        read: false,
      ),
    ]);
    AppServices.ready.value = true;
  });

  Future<void> walk(
    WidgetTester tester,
    String name,
    Widget screen,
    int stops, {
    CartModel? withCart,
  }) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => withCart ?? CartModel()),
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
                child: screen is Scaffold ? screen : Scaffold(body: screen),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));

    Future<void> shoot(int i) async {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File('/tmp/walk/$name-$i.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    await shoot(0);
    for (var i = 1; i <= stops; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 220));
      final node = FocusManager.instance.primaryFocus;
      final chain = <String>[];
      node?.context?.visitAncestorElements((e) {
        chain.add(e.widget.runtimeType.toString());
        return chain.length < 8;
      });
      final ro = node?.context?.findRenderObject();
      final rect = ro is RenderBox
          ? (ro.localToGlobal(Offset.zero) & ro.size).toString()
          : 'no box';
      debugPrint('FOCUS $name $i -> $rect :: ${chain.join(' < ')}');
      await shoot(i);
    }
  }

  testWidgets('focus walk everywhere', (tester) async {
    Directory('/tmp/walk').createSync(recursive: true);
    await walk(tester, '01-splash', const SplashScreen(), 2);
    await walk(tester, '02-onboarding', const OnboardingScreen(), 4);
    await walk(tester, '03-login', const LoginScreen(), 5);
    await walk(tester, '04-home', const HomeScreen(), 8);
    await walk(tester, '05-explore', const ExploreScreen(), 8);
    await walk(tester, '06-restaurants', const RestaurantsScreen(), 8);
    await walk(
      tester,
      '07-filter',
      FilterScreen(title: 'Burgers', products: Catalog.products),
      6,
    );
    await walk(
      tester,
      '08-product',
      ProductDetailsScreen(product: Catalog.products.first),
      8,
    );
    await walk(
      tester,
      '09-restaurant',
      RestaurantDetailsScreen(restaurant: Catalog.restaurants.first),
      8,
    );
    await walk(tester, '10-cart', const CartScreen(), 6, withCart: cart);
    await walk(
      tester,
      '11-confirmation',
      OrderConfirmationScreen(order: order),
      3,
    );
    await walk(tester, '12-orders', const OrdersScreen(), 6);
    await walk(tester, '13-tracking', OrderTrackingScreen(order: order), 5);
    await walk(tester, '14-notifications', const NotificationsScreen(), 6);
    await walk(tester, '15-profile', const ProfileScreen(), 8);
    await walk(tester, '16-addresses', const AddressesScreen(), 5);
    await walk(tester, '17-help', const HelpSupportScreen(), 5);
    await walk(tester, '18-settings', const SettingsScreen(), 4);
  });
}
