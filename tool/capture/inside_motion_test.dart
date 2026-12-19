// Motion inside the screens, caught frame by frame: the entrance a list makes,
// and the answer a control gives when it is used. One strip per screen.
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
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/widgets/cart_item_card.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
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
    AppServices.auth = FakeAuth(
      user: const AppUser(
        uid: 'u1',
        email: 'mostafa@bite.app',
        displayName: 'Mostafa',
      ),
    );
    final orders = FakeOrders();
    orders.saved.addAll(Catalog.orders);
    AppServices.orders = orders;
    AppServices.notifications = FakeNotifications(const <AppNotification>[]);
    AppServices.ready.value = true;
  });

  Future<void> sequence(
    WidgetTester tester,
    String name,
    Widget screen, {
    Future<void> Function()? act,
    CartModel? cart,
    bool reduce = false,
    Duration settleFirst = Duration.zero,
    double height = 844,
    Duration warm = Duration.zero,
    bool needsRouter = false,
    List<int> steps = const <int>[55, 55, 55, 55, 70, 100, 140, 200],
  }) async {
    tester.view.physicalSize = Size(390, height) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Directory('/tmp/inside').createSync(recursive: true);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => cart ?? CartModel()),
          authProvider.overrideWith((ref) => AppServices.auth),
        ],
        child: MediaQuery(
          data: MediaQueryData(
            size: Size(390, height),
            disableAnimations: reduce,
          ),
          child: needsRouter
              ? MaterialApp.router(
                  theme: AppTheme.light,
                  debugShowCheckedModeBanner: false,
                  routerConfig: GoRouter(
                    initialLocation: '/',
                    routes: <RouteBase>[
                      GoRoute(
                        path: '/',
                        builder: (context, state) => RepaintBoundary(
                          key: key,
                          child: ColoredBox(
                            color: OtlobColors.paper,
                            child: screen,
                          ),
                        ),
                      ),
                      GoRoute(
                        path: '/cart',
                        builder: (context, state) => const ColoredBox(
                          color: OtlobColors.paper,
                          child: SizedBox.expand(),
                        ),
                      ),
                    ],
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

    Future<void> shoot(String label) async {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File('/tmp/inside/$name-$label.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    // A screen whose motion is the answer to a tap is allowed to finish
    // arriving first, so the strip shows the answer and not the entrance.
    if (settleFirst > Duration.zero) {
      await tester.pump(settleFirst);
      // A fetch that finishes inside one long pump still needs a frame to be
      // built in. When a tap follows, the entrance is allowed to finish first
      // so the strip shows the answer and not the arrival.
      await tester.pump(const Duration(milliseconds: 16));
      if (act != null) {
        await tester.pump(const Duration(milliseconds: 600));
      }
      if (warm > Duration.zero) {
        await tester.pump(warm);
      }
    }
    // The frame before the tap, so the strip has something to change from.
    await tester.pump();
    await shoot('pre');
    if (act != null) {
      await act();
      await tester.pump();
    }
    await shoot('t000');
    var elapsed = 0;
    for (final step in steps) {
      await tester.pump(Duration(milliseconds: step));
      elapsed += step;
      await shoot('t${elapsed.toString().padLeft(3, '0')}');
    }
    await tester.pump(const Duration(milliseconds: 400));
    await shoot('t-done');
  }

  testWidgets('home arrives in order', (tester) async {
    // The fetch is allowed to finish first, so the strip shows the grid
    // arriving rather than the skeleton it waits behind.
    await sequence(
      tester,
      'home',
      const HomeScreen(),
      // Just past the fetch, so the frames catch the grid arriving and not
      // the skeleton it waits behind.
      settleFirst: const Duration(milliseconds: 400),
      // The grid's own cards start at 495 ms (nine steps of 55), so the strip
      // begins just before the first of them and steps at the same 55 ms.
      warm: const Duration(milliseconds: 470),
      steps: const <int>[55, 55, 55, 55, 55, 55],
      // Tall enough that the card grid is in frame while it arrives, which is
      // the motion this strip is about.
      height: 1560,
    );
  });

  testWidgets('orders arrive in order', (tester) async {
    await sequence(tester, 'orders', const OrdersScreen());
  });

  testWidgets('the restaurant cart bar answers the add', (tester) async {
    await sequence(
      tester,
      'restaurant',
      RestaurantDetailsScreen(
        restaurant: Catalog.restaurantById('burger-house'),
      ),
      settleFirst: const Duration(milliseconds: 900),
      act: () async {
        // The first dish's own add button, not any control that happens to
        // carry the word.
        final add = find.byIcon(Icons.add_rounded);
        expect(add, findsWidgets);
        await tester.tap(add.first);
      },
    );
  });

  testWidgets('explore answers a search', (tester) async {
    await sequence(
      tester,
      'explore',
      const ExploreScreen(),
      settleFirst: const Duration(milliseconds: 700),
      act: () async {
        await tester.enterText(find.byType(TextField).first, 'matcha');
        await tester.pump();
      },
    );
  });

  testWidgets('the product answers add to cart', (tester) async {
    await sequence(
      tester,
      'product',
      ProductDetailsScreen(product: Catalog.productById('iced-coffee')),
      needsRouter: true,
      settleFirst: const Duration(milliseconds: 700),
      act: () async {
        await tester.tap(find.byKey(const ValueKey<String>('add')));
      },
    );
  });

  testWidgets('the profile arrives one row at a time', (tester) async {
    await sequence(
      tester,
      'profile',
      const ProfileScreen(),
      height: 1100,
    );
  });

  testWidgets('the cart total answers the stepper', (tester) async {
    await sequence(
      tester,
      'cart',
      const CartScreen(),
      cart: designCart(),
      settleFirst: const Duration(milliseconds: 900),
      act: () async {
        await tester.tap(
          find.descendant(
            of: find.byType(CartItemCard).first,
            matching: find.byIcon(Icons.add_rounded),
          ),
        );
      },
    );
  });
}
