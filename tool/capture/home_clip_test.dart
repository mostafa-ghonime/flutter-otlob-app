// Records home from the top to the bottom, slowly enough to be watched: the
// header, the banner turning over, then the categories, the brands and the
// cards arriving as the page comes down.
//
//   flutter test tool/capture/home_clip_test.dart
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
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

const Size _phone = Size(390, 844);
const String _out = '/tmp/capture/home-frames';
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

  // Icons are an SDK font, not a bundled asset: without it every Icon renders
  // as an empty square and the clip would lie about the page.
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

Widget _app(Widget child, {CartModel? cart}) {
  return ProviderScope(
    overrides: [
      cartProvider.overrideWith((ref) => cart ?? CartModel()),
      // One fixed hour, so the greeting cannot change between two recordings.
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 17, 9, 30)),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: _key,
        // Paper behind every frame: a transparent pixel encodes as black in
        // the mp4, and a scrolled list leaves a band of them above the fold.
        child: ColoredBox(
          color: OtlobColors.paper,
          child: Material(color: Colors.transparent, child: child),
        ),
      ),
    ),
  );
}

Future<void> _decodeImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 600)),
  );
}

Future<void> _write(WidgetTester tester) async {
  final boundary =
      _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  _frame += 1;
  File(
    '$_out/${_frame.toString().padLeft(4, '0')}.png',
  ).writeAsBytesSync(data!.buffer.asUint8List());
}

Future<void> _record(WidgetTester tester, int frames) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(_step);
    await tester.runAsync(() => _write(tester));
  }
}

void main() {
  setUpAll(() async {
    Directory(_out).createSync(recursive: true);
    for (final entity in Directory(_out).listSync()) {
      entity.deleteSync();
    }
    await _loadFonts();
  });

  testWidgets('records home from the top to the bottom', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cart = CartModel()
      ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2);
    await tester.pumpWidget(_app(const HomeScreen(), cart: cart));
    await tester.pump(const Duration(milliseconds: 60));
    await _decodeImages(tester);

    // The top, 2s: the header arriving, the banner turning over on its own.
    await _record(tester, 80);

    // The page coming down, in small steps so the cards arrive on the way
    // rather than between two frames, then held so the last row can be read.
    final scrollable = find.byType(Scrollable).first;
    for (var i = 0; i < 26; i++) {
      await tester.drag(scrollable, const Offset(0, -55));
      await _record(tester, 6);
    }
    await _record(tester, 48);
  });
}
