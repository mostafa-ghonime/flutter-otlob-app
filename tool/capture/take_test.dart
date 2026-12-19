// One continuous take from the running app: the splash drawing the mark, the
// onboarding app bar, the login, and the home with its drifting categories.
//
// Frames are the app's own tree painted at the moment the app would be at; the
// harness advances the clock 33 ms at a time and writes what the frame holds.
// Nothing is composited, slowed down or held.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../../test/support/fake_auth.dart';
import '../../test/support/fake_notifications.dart';
import '../../test/support/fake_orders.dart';

void main() {
  final dir = Directory('/tmp/take')..createSync(recursive: true);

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

  Future<void> take(WidgetTester tester, int hour, String name) async {
    // Signed out at launch so the splash leads to onboarding and the login;
    // signing in with the demo account is what takes the app to the home.
    final auth = FakeAuth(displayName: 'Mostafa');
    AppServices.auth = auth;
    // Seeded history, so the home opens on the card it shows a returning
    // reader rather than on the first-run card.
    AppServices.orders = FakeOrders()
      ..saved.addAll(<Order>[
        // Four mornings from Costa: a morning habit.
        for (final day in <int>[18, 17, 16, 15])
          Order(
            number: '1024$day',
            placedAt: DateTime(2026, 12, day, 8, 10),
            status: OrderStatus.delivered,
            itemCount: 1,
            deliveryType: 'Delivery',
            total: 120,
            photos: const <String>[
              'assets/imagery/products/treated/vanilla-latte.jpg',
            ],
            vendor: 'Costa',
          ),
        // Three evenings from Cilantro: an evening habit.
        for (final day in <int>[18, 17, 16])
          Order(
            number: '2024$day',
            placedAt: DateTime(2026, 12, day, 21, 5),
            status: OrderStatus.delivered,
            itemCount: 2,
            deliveryType: 'Delivery',
            total: 395,
            photos: const <String>[
              'assets/imagery/products/treated/chocolate-chip-cookie.jpg',
            ],
            vendor: 'Cilantro',
          ),
      ]);
    AppServices.notifications = FakeNotifications(const <AppNotification>[]);
    AppServices.ready.value = true;
    auth.calls.clear();

    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final key = GlobalKey();
    var index = 0;
    final out = Directory('/tmp/$name')..createSync(recursive: true);

    Future<void> shoot() async {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File('${out.path}/frame-${index.toString().padLeft(4, '0')}.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
        index++;
      });
    }

    Future<void> frames(int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 33));
        await shoot();
      }
    }

    final router = createRouter(initialLocation: AppRoutes.splash);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          // The take is recorded on a fixed clock, once in the morning and
          // once in the evening, so the two homes differ by the hour alone.
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 18, hour, 20)),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          builder: (context, child) => RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: OtlobColors.paper,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // The splash: the mark draws itself.
    await frames(62);
    // Onboarding, where a signed-out launch lands.
    await frames(30);
    // The login.
    router.go(AppRoutes.login);
    await tester.pump();
    await frames(34);
    // Sign in, which is what takes the app to the home.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'demo@otlob.app');
    await tester.enterText(fields.at(1), 'demo-password');
    await tester.pump();
    await tester.tap(find.text('Log in'));
    await tester.pump();
    await frames(24);
    // The home, long enough for the categories to visibly drift.
    await frames(120);
    // Then a short scroll, so the heading over the grid - which names the part
    // of the day the reader is in - is on screen in both takes.
    await tester.drag(find.byType(ListView).first, const Offset(0, -430));
    await tester.pump();
    await frames(55);

    // ignore: avoid_print
    print('$name frames: $index');
  }

  testWidgets('a morning take', (tester) async {
    await take(tester, 7, 'take-am');
  });

  testWidgets('an evening take', (tester) async {
    await take(tester, 21, 'take-pm');
  });
}
