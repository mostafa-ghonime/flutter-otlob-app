// The focus ring, caught in the act: each screen is walked with the Tab key
// and every stop is written out, so the ring can be seen rather than trusted.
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
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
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

  Future<void> walk(
    WidgetTester tester,
    String name,
    Widget screen,
    int stops,
  ) async {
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
        File('/tmp/focus/$name-$i.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    await shoot(0);
    for (var i = 1; i <= stops; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 200));
      final node = FocusManager.instance.primaryFocus;
      final chain = <String>[];
      node?.context?.visitAncestorElements((e) {
        chain.add(e.widget.runtimeType.toString());
        return chain.length < 6;
      });
      debugPrint('FOCUS $name $i -> ${node?.debugLabel} :: ${chain.join(' < ')}');
      await shoot(i);
    }
  }

  testWidgets('focus walk', (tester) async {
    Directory('/tmp/focus').createSync(recursive: true);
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

    await walk(tester, 'home', const HomeScreen(), 6);
    await walk(tester, 'explore', const ExploreScreen(), 5);
    await walk(
      tester,
      'restaurant',
      RestaurantDetailsScreen(restaurant: Catalog.restaurants.first),
      5,
    );
    await walk(tester, 'settings', const SettingsScreen(), 4);
  });
}
