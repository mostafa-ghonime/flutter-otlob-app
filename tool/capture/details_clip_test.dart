// Captures the product page and the restaurant page: one still each, and a
// clip of the restaurant switching tabs.
//
//   flutter test test/capture/details_clip_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

const Size _phone = Size(390, 844);
const String _frames = '/tmp/capture/details-frames';
const String _stills = '/tmp/capture/stills';
const Duration _step = Duration(milliseconds: 25);
final GlobalKey _key = GlobalKey();

int _frame = 0;

Future<void> _loadFonts() async {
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
}

Future<void> _save(String path) async {
  final boundary =
      _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  File(path).writeAsBytesSync(data!.buffer.asUint8List());
}

Future<void> _record(WidgetTester tester, int frames) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(_step);
    _frame += 1;
    await tester.runAsync(
      () => _save('$_frames/${_frame.toString().padLeft(4, '0')}.png'),
    );
  }
}

Future<void> _decodeImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 600)),
  );
}

Widget _app(Widget child) {
  return ProviderScope(
    overrides: [
      cartProvider.overrideWith((ref) => CartModel()),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 18, 9, 30)),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: _key,
        child: ColoredBox(
          color: OtlobColors.paper,
          child: Material(color: Colors.transparent, child: child),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    debugPaintBaselinesEnabled = false;
    debugPaintSizeEnabled = false;
    debugPaintPointersEnabled = false;
    debugRepaintRainbowEnabled = false;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    for (final dir in <String>[_frames, _stills]) {
      Directory(dir).createSync(recursive: true);
      for (final entity in Directory(dir).listSync()) {
        entity.deleteSync();
      }
    }
    await _loadFonts();
  });

  testWidgets('records the product and the restaurant', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        ProductDetailsScreen(
          product: Catalog.productById('double-caramel-frappuccino'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await _decodeImages(tester);
    await tester.pumpAndSettle();
    await _decodeImages(tester);
    await tester.pump();
    await tester.runAsync(() => _save('$_stills/product.png'));

    await tester.pumpWidget(
      _app(RestaurantDetailsScreen(restaurant: Catalog.restaurants.first)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await _decodeImages(tester);
    await _record(tester, 40);
    await tester.runAsync(() => _save('$_stills/restaurant.png'));

    // The tabs, so the clip shows the page changing section rather than a still.
    for (final tab in <String>['Burgers', 'Drinks']) {
      final finder = find.text(tab);
      if (finder.evaluate().isEmpty) {
        continue;
      }
      await tester.tap(finder.first);
      await _record(tester, 44);
    }
  });
}
