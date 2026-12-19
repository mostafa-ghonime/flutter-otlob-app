// One still per screen, at the phone the design was drawn for, with the
// animations settled so nothing is caught mid-stagger.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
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
    final arabic = FontLoader('NotoSansArabic')
      ..addFont(rootBundle.load('assets/fonts/arabic/NotoSansArabic-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/arabic/NotoSansArabic-SemiBold.ttf'));
    await arabic.load();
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

  // Two dishes from the one restaurant the cart is open on: the cart takes a
  // single kitchen at a time, so a second restaurant's dish is refused.
  final cart = CartModel()
    ..add(Catalog.productById('vanilla-latte'), quantity: 2)
    ..add(Catalog.productById('cappuccino'), quantity: 1);
  final order = cart.placeOrder(number: 10247)!;
  // The order empties the cart it was placed from, so the cart screen is shot
  // from its own copy of the same two lines.
  final shownCart = CartModel()
    ..add(Catalog.productById('vanilla-latte'), quantity: 2)
    ..add(Catalog.productById('cappuccino'), quantity: 1);
  // The order the confirmation screen was handed is the order the history and
  // the tracking page read back: one order, three screens.
  final orders = FakeOrders()..saved.add(order);

  setUp(() {
    AppServices.auth = FakeAuth(user: const AppUser(uid: 'u1', email: 'mostafa@bite.app', displayName: 'Mostafa'));
    AppServices.orders = orders;
    // The words are the writer's own, for the state the order is actually in:
    // a notification that says the courier has it while the tracking page has
    // it in the kitchen is two screens disagreeing about one order.
    AppServices.notifications = FakeNotifications(<AppNotification>[
      AppNotification(
        id: 'n1',
        title: 'Order #10247 is being prepared',
        body: 'The kitchen has your order and has started on it.',
        at: DateTime(2026, 12, 18, 12),
        read: false,
      ),
      AppNotification(
        id: 'n2',
        title: 'Order #10246 arrived',
        body: 'Delivered. The order is in your order history.',
        at: DateTime(2026, 12, 17, 20),
        read: true,
      ),
    ]);
    AppServices.ready.value = true;
  });

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Widget screen, {
    Size size = const Size(390, 844),
    double textScale = 1,
    CartModel? withCart,
    bool withRouter = false,
    bool swallowNavigation = false,
    bool scrollToEnd = false,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    // The launch screen opens the app when its arrival ends, so it needs a
    // router to open into; the other screens are handed straight to the frame.
    final router = withRouter
        ? GoRouter(
            initialLocation: '/',
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder: (context, state) => ColoredBox(
                  color: OtlobColors.paper,
                  child: Scaffold(body: screen),
                ),
              ),
              GoRoute(
                path: '/onboarding',
                builder: (context, state) => const SizedBox.shrink(),
              ),
              GoRoute(
                path: '/home',
                builder: (context, state) => const SizedBox.shrink(),
              ),
            ],
          )
        : null;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => withCart ?? CartModel()),
          authProvider.overrideWith((ref) => AppServices.auth),
        ],
        child: MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
          child: router != null
              ? RepaintBoundary(
                  key: key,
                  child: MaterialApp.router(
                    theme: AppTheme.light,
                    debugShowCheckedModeBanner: false,
                    routerConfig: router,
                  ),
                )
              : MaterialApp(
                  theme: AppTheme.light,
                  debugShowCheckedModeBanner: false,
                  home: RepaintBoundary(
                    key: key,
                    child: ColoredBox(
                      color: OtlobColors.paper,
                      child: screen is Scaffold
                          ? screen
                          : Scaffold(body: screen),
                    ),
                  ),
                ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // The splash plays its arrival before it draws the mark, and a still taken
    // early is a sheet of blank paper.
    await tester.pump(const Duration(seconds: 2));
    // 2800 ms on the home's clock is inside the loop's hold, where the mark is
    // fully drawn. pumpAndSettle is not an option: the loop never settles, and
    // a settle would either hang or catch the mark mid-fade.
    await tester.pump(const Duration(milliseconds: 500));
    // A screen whose list is built after its fetch starts its entrance on the
    // frame after the data lands, and an asset image decodes off the fake
    // clock: without both waits the picture is a page of paper with the header
    // on it.
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 700)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    if (scrollToEnd) {
      // The end of a list is where the bar over it is paid for: this frame is
      // taken with the last row pulled up, so the padding under it can be seen.
      // Dragged from the left of the rows, where no button sits.
      await tester.dragFrom(const Offset(60, 420), const Offset(0, -3000));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    if (swallowNavigation) {
      // The launch screen asks its router to open the app when the arrival
      // ends. There is no app to open into in a still, and the screen stays on
      // the mark, which is the frame wanted here.
      while (tester.takeException() != null) {}
    }
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('every screen', (tester) async {
    Directory('/tmp/shots').createSync(recursive: true);
    // The launch screen asks the device whether the arrival has played before
    // and opens the app when its hold ends: in a still neither answer exists,
    // so the mode is fixed and the hold is long enough to photograph.
    await shoot(
      tester,
      '01-splash',
      const SplashScreen(
        mode: SplashMode.full,
        holdFor: Duration(minutes: 5),
      ),
      swallowNavigation: true,
    );
    await shoot(tester, '02-onboarding', const OnboardingScreen());
    await shoot(tester, '03-login', const LoginScreen());
    await shoot(tester, '04-home', const HomeScreen());
    await shoot(tester, '05-explore', const ExploreScreen());
    await shoot(tester, '06-product', ProductDetailsScreen(product: Catalog.products.first));
    await shoot(tester, '07-restaurant', RestaurantDetailsScreen(restaurant: Catalog.restaurants.first));
    await shoot(
      tester,
      '08-cart',
      const CartScreen(),
      withCart: shownCart,
    );
    await shoot(tester, '09-confirmation', OrderConfirmationScreen(order: order));
    await shoot(tester, '10-orders', const OrdersScreen());
    await shoot(tester, '11-tracking', OrderTrackingScreen(order: order));
    await shoot(tester, '12-profile', const ProfileScreen());
    await shoot(tester, '13-settings', const SettingsScreen());
    await shoot(tester, '14-notifications', const NotificationsScreen());
    await shoot(tester, '15-home-320-200', const HomeScreen(), size: const Size(320, 760), textScale: 2);
    await shoot(tester, '16-login-320-200', const LoginScreen(), size: const Size(320, 760), textScale: 2);
    await shoot(tester, '17-addresses', const AddressesScreen());
    await shoot(tester, '18-help', const HelpSupportScreen());
    await shoot(tester, '19-explore-320', const ExploreScreen(), size: const Size(320, 760));
    await shoot(tester, '20-explore-320-200', const ExploreScreen(), size: const Size(320, 760), textScale: 2);
    await shoot(tester, '21-restaurant-320', RestaurantDetailsScreen(restaurant: Catalog.restaurants.first), size: const Size(320, 760));
    await shoot(tester, '22-restaurant-320-end', RestaurantDetailsScreen(restaurant: Catalog.restaurants.first), size: const Size(320, 760), scrollToEnd: true);
  });
}
