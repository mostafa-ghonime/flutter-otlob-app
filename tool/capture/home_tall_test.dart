// Home at a taller viewport, so the product grid with its photographs is in
// one frame instead of below the fold.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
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

  testWidgets('home tall', (tester) async {
    tester.view.physicalSize = const Size(390, 1500) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: const ColoredBox(
              color: OtlobColors.paper,
              child: Scaffold(
                backgroundColor: Colors.transparent,
                body: HomeScreen(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 80));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1200)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    // Bring the product grid into the frame: the photographs are the point of
    // this capture.
    await tester.drag(find.byType(HomeScreen), const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 700)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    // Precache every photograph, so the frame is captured with pictures in it
    // rather than mid-decode. This is a harness need, not an app one: a device
    // decodes these long before a person scrolls to them.
    final context = key.currentContext!;
    await tester.runAsync(() async {
      for (final path in <String>[
        'assets/imagery/products/treated/caramel-frappuccino.jpg',
        'assets/imagery/products/treated/chocolate-chip-cookie.jpg',
        'assets/imagery/products/treated/vanilla-latte.jpg',
        'assets/imagery/products/treated/dark-chocolate-mocha.jpg',
        'assets/imagery/products/treated/macchiato.jpg',
      ]) {
        await precacheImage(AssetImage(path), context);
      }
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/home-tall.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
