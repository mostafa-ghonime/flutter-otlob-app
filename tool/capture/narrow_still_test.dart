// The four screens a person meets first, at the narrowest width and at twice
// the text size: the pictures that decide whether the reflow is ugly, which no
// assertion can answer.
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
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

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

  Future<void> shoot(WidgetTester tester, Widget screen, String out) async {
    tester.view.physicalSize = const Size(320, 780) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith(
            (ref) => CartModel()..add(Catalog.products.first, quantity: 2),
          ),
        ],
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 780),
            textScaler: TextScaler.linear(2),
          ),
          child: MaterialApp(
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
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File(out).writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('login narrow', (tester) async {
    await shoot(tester, const LoginScreen(), '/tmp/narrow-login.png');
  });
  testWidgets('home narrow', (tester) async {
    await shoot(tester, const HomeScreen(), '/tmp/narrow-home.png');
  });
  testWidgets('product narrow', (tester) async {
    await shoot(
      tester,
      ProductDetailsScreen(product: Catalog.products.first),
      '/tmp/narrow-product.png',
    );
  });
  testWidgets('cart narrow', (tester) async {
    await shoot(tester, const CartScreen(), '/tmp/narrow-cart.png');
  });
}
