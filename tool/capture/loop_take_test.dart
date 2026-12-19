// The home's header loop, recorded from the app's own tree: the mark draws,
// holds, fades and returns, over two full turns of the four-second loop.
//
// Frames are what the tree paints as the harness advances the clock 33 ms at a
// time. Nothing is composited, slowed down or held.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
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

  testWidgets('the header loop', (tester) async {
    AppServices.auth = FakeAuth(
      user: const AppUser(
        uid: 'u1',
        email: 'mostafa@bite.app',
        displayName: 'Mostafa',
      ),
    );
    AppServices.orders = FakeOrders()
      ..saved.addAll(<Order>[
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

    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final out = Directory('/tmp/take-loop')..createSync(recursive: true);
    for (final f in out.listSync()) {
      f.deleteSync();
    }
    final key = GlobalKey();
    var index = 0;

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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          clockProvider.overrideWithValue(
            () => DateTime(2026, 12, 19, 7, 20),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: OtlobColors.paper,
              child: const Scaffold(body: HomeScreen()),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // 300 frames at 33 ms: 9.9 s, two and a half turns of the 4 s loop.
    for (var i = 0; i < 300; i++) {
      await tester.pump(const Duration(milliseconds: 33));
      await shoot();
    }
    // ignore: avoid_print
    print('loop frames: $index');
  });
}
