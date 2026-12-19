// Two route changes, caught while they are happening: a dish opening out of a
// list on the shared axis, and a confirmation fading through.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/cart/order_confirmation_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/models/app_user.dart';

import '../../test/support/fake_auth.dart';
import '../../test/support/fake_notifications.dart';
import '../../test/support/fake_orders.dart';

void main() {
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

  Future<void> strip(
    WidgetTester tester,
    String name,
    Widget Function() next,
    Page<void> Function(Widget) page,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Directory('/tmp/route').createSync(recursive: true);

    final key = GlobalKey();
    Widget app(List<Page<void>> pages, {bool animate = true}) => ProviderScope(
          overrides: [
            cartProvider.overrideWith((ref) => CartModel()),
            authProvider.overrideWith((ref) => AppServices.auth),
          ],
          child: MediaQuery(
          data: MediaQueryData(disableAnimations: !animate),
          child: MaterialApp(
            theme: AppTheme.light,
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: key,
              child: Navigator(
                pages: pages,
                onDidRemovePage: (Page<Object?> page) {},
              ),
            ),
          ),
          ),
        );

    // The screen being left has content of its own, so the recording shows a
    // page travelling out as well as one travelling in.
    final first = MaterialPage<void>(
      child: const ColoredBox(
        color: OtlobColors.paper,
        child: Material(child: ExploreScreen()),
      ),
    );
    await tester.pumpWidget(app(<Page<void>>[first]));
    await tester.pump(const Duration(milliseconds: 300));

    Future<void> shoot(String label) async {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File('/tmp/route/$name-$label.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    await tester.pumpWidget(app(<Page<void>>[first, page(next())]));
    await tester.pump();
    var elapsed = 0;
    for (final step in <int>[40, 60, 80, 100, 120]) {
      await tester.pump(Duration(milliseconds: step));
      elapsed += step;
      await shoot('t${elapsed.toString().padLeft(3, '0')}');
    }
    await tester.pump(const Duration(milliseconds: 400));
    // The last frame is the finished page, so it is taken the way every other
    // screen still in this project is: with motion off, which is what makes a
    // photograph paint on the frame it arrives instead of fading in over the
    // next quarter second.
    await tester.pumpWidget(
      app(<Page<void>>[first, page(next())], animate: false),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(() async {
      final context = key.currentContext!;
      for (final path in <String>[
        'assets/imagery/products/treated/iced-coffee.jpg',
      ]) {
        await precacheImage(AssetImage(path), context);
      }
    });
    await tester.pump(const Duration(milliseconds: 300));
    await shoot('t-settled');
  }

  testWidgets('product opens on the shared axis', (tester) async {
    await strip(
      tester,
      'product',
      // A dish that carries its own photograph, so the settled frame shows the
      // page a reader actually gets: picture, name, price, options.
      () => ProductDetailsScreen(product: Catalog.productById('iced-coffee')),
      sharedAxisPage,
    );
  });

  testWidgets('confirmation fades through', (tester) async {
    await strip(
      tester,
      'confirm',
      () => OrderConfirmationScreen(order: Catalog.orders.first),
      fadeThroughPage,
    );
  });
}
