// The home in its three honest states, captured from the built screen rather
// than drawn: a habit the history proves, the fallback to the last order, and
// the grid where a dish has no photograph.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/category_chip.dart';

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
    final loader = FontLoader('MaterialIcons')
      ..addFont(
        Future<ByteData>.value(
          ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync())),
        ),
      );
    await loader.load();
  });

  // A Thursday, so "3 of your last 5 Thursdays" is checkable by eye.
  final thursday = DateTime(2026, 12, 17, 15, 10);

  Order order(String vendor, DateTime at) => Order(
    number: '1024${at.day}',
    placedAt: at,
    status: OrderStatus.delivered,
    itemCount: 1,
    deliveryType: 'Delivery',
    total: 120,
    photos: const <String>[],
    vendor: vendor,
  );

  Future<void> shoot(
    WidgetTester tester,
    String name,
    List<Order> history, {
    bool scrollToGrid = false,
  }) async {
    AppServices.auth = FakeAuth(
      user: const AppUser(uid: 'u1', email: 'mostafa@bite.app', displayName: 'Mostafa'),
    );
    final orders = FakeOrders();
    orders.saved.addAll(history);
    AppServices.orders = orders;
    AppServices.notifications = FakeNotifications(<AppNotification>[
      AppNotification(
        id: 'n1',
        title: 'Order #10246 arrived',
        body: 'Delivered. The order is in your order history.',
        at: DateTime(2026, 12, 16, 20),
        read: true,
      ),
    ]);
    AppServices.ready.value = true;

    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          clockProvider.overrideWithValue(() => thursday),
        ],
        child: MediaQuery(
          // The rail drifts while it is on screen, so a still capture asks for
          // the reduced-motion state: a still of a moving row is a still of
          // one instant, and the drift has its own recording.
          data: const MediaQueryData(
            size: Size(390, 844),
            disableAnimations: true,
          ),
          child: MaterialApp(
            theme: AppTheme.light,
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: key,
              // The shell paints the paper under every screen; the harness has
              // to paint it too, or the tiles that sit on paper vanish.
              child: const Material(
                color: OtlobColors.paper,
                child: HomeScreen(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      for (final product in Catalog.products) {
        if (product.imageAsset != null) {
          await precacheImage(
            AssetImage(product.imageAsset!),
            tester.element(find.byType(HomeScreen).first),
          );
        }
      }
    });
    await tester.pump();
    if (scrollToGrid) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
    }
    // What the tiles actually measure, printed rather than eyeballed.
    final tiles = find.byType(CategorySquareTile);
    final widths = <String>[
      for (var i = 0; i < tiles.evaluate().length && i < 5; i++)
        '${i}:${tester.getSize(tiles.at(i)).width.toStringAsFixed(1)}',
    ];
    // ignore: avoid_print
    print('tile widths $name -> ${widths.join(", ")}');
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/home-$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('habit', (tester) async {
    await shoot(tester, 'habit', <Order>[
      order('Costa', DateTime(2026, 12, 17, 15)),
      order('Costa', DateTime(2026, 12, 10, 15)),
      order('Costa', DateTime(2026, 12, 3, 15)),
      order('Starbucks', DateTime(2026, 11, 26, 15)),
      order('Starbucks', DateTime(2026, 11, 19, 15)),
    ]);
  });

  testWidgets('fallback', (tester) async {
    await shoot(tester, 'fallback', <Order>[
      order('Costa', DateTime(2026, 12, 17, 15)),
      order('Costa', DateTime(2026, 12, 10, 15)),
    ]);
  });

  // The state a new account is in after one order: enough history to prove
  // the last thing ordered, not enough to call anything a habit.
  testWidgets('one-order', (tester) async {
    await shoot(tester, 'one-order', <Order>[
      order('Costa', DateTime(2026, 12, 17, 15)),
    ]);
  });

  testWidgets('gaps', (tester) async {
    await shoot(tester, 'gaps', <Order>[
      order('Costa', DateTime(2026, 12, 17, 15)),
    ], scrollToGrid: true);
  });
}
