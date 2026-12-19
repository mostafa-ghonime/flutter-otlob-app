// The mark drawing itself, recorded from the built screens rather than drawn.
//
// Every frame below is the app's own widget tree painted by its own painter at
// the time the app would be at: the harness advances the clock 33 ms at a time
// and writes what the frame actually contains, then the frames are encoded at
// 30 fps. Nothing is composited, slowed down or held.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../../test/support/fake_auth.dart';
import '../../test/support/fake_notifications.dart';
import '../../test/support/fake_orders.dart';
import 'package:otlob_app/models/app_user.dart';

void main() {
  final dir = Directory('/tmp/reel')..createSync(recursive: true);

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

  testWidgets('the mark draws itself', (tester) async {
    // Signed out, so the splash opens onto onboarding and the login screen is
    // reachable: the router sends a signed-in session straight to home, which
    // is why the first take of this recording never showed the login at all.
    AppServices.auth = FakeAuth();
    AppServices.orders = FakeOrders();
    AppServices.notifications = FakeNotifications(const <AppNotification>[]);
    AppServices.ready.value = true;

    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final key = GlobalKey();
    var index = 0;

    Future<void> shoot() async {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File(
          '${dir.path}/frame-${index.toString().padLeft(3, '0')}.png',
        ).writeAsBytesSync(data!.buffer.asUint8List());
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
        overrides: [cartProvider.overrideWith((ref) => CartModel())],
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

    // The splash, from its first frame to the one where it hands over.
    await frames(62);
    // The splash hands over to onboarding, which is where a signed-out launch
    // lands: a short hold on it, then the login screen.
    await frames(10);
    router.go(AppRoutes.login);
    await tester.pump();
    await frames(40);

    // The confirmation, which only exists after a checkout: mounted on its own
    // and cut in, which is the one cut in the recording.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [cartProvider.overrideWith((ref) => CartModel())],
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: const ColoredBox(
              color: OtlobColors.paper,
              child: OrderConfirmationScreen(),
            ),
          ),
        ),
      ),
    );
    await frames(40);

    // ignore: avoid_print
    print('frames: $index');
  });
}
