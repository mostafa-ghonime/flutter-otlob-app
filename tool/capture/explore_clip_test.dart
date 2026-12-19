// Captures the Explore screen: one still at rest, one with results, and a clip
// where the search does the moving.
//
//   flutter test test/capture/explore_clip_test.dart
//
// Frames land in /tmp/capture/explore-frames for tool/make_clip.sh; stills land
// in /tmp/capture/stills.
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
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

const Size _phone = Size(390, 844);
const String _frames = '/tmp/capture/explore-frames';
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

Future<void> _write(WidgetTester tester) async {
  _frame += 1;
  await _save('$_frames/${_frame.toString().padLeft(4, '0')}.png');
}

Future<void> _record(WidgetTester tester, int frames) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(_step);
    await tester.runAsync(() => _write(tester));
  }
}

Future<void> _decodeImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 600)),
  );
}

Widget _app(Widget child, {CartModel? cart}) {
  return ProviderScope(
    overrides: [
      cartProvider.overrideWith((ref) => cart ?? CartModel()),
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

  testWidgets('records explore and home', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Home, settled, for its still.
    final cart = CartModel()
      ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2);
    await tester.pumpWidget(_app(const HomeScreen(), cart: cart));
    await tester.pump(const Duration(milliseconds: 60));
    await _decodeImages(tester);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    // Settling builds the tiles and the cards, so the pictures need real time
    // again before the still is taken; without this the frame is empty boxes.
    await _decodeImages(tester);
    await tester.pump();
    await tester.runAsync(() => _save('$_stills/home.png'));

    // Explore at rest, and the clip: entrance, the field taking the ring, a
    // query landing on dishes, a query that matches nothing, and the way back.
    await tester.pumpWidget(_app(const ExploreScreen()));
    await _decodeImages(tester);
    await _record(tester, 44);
    await tester.runAsync(() => _save('$_stills/explore.png'));

    await tester.tap(find.byType(TextField));
    await _record(tester, 16);
    await tester.enterText(find.byType(TextField), 'latte');
    await _record(tester, 60);
    await tester.runAsync(() => _save('$_stills/explore-results.png'));

    await tester.enterText(find.byType(TextField), 'zzz');
    await _record(tester, 60);

    await tester.tap(find.text('Clear the search'));
    await _record(tester, 40);
  });
}
