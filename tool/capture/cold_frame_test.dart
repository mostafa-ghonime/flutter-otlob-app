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

  testWidgets('home cold', (tester) async {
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
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    // Fake time, so the entrance animation has finished but no image decode has
    // been given real time to run: this is the frame a person on a slow phone
    // sees when the pictures have not arrived yet.
    await tester.pump(const Duration(milliseconds: 900));
    // Bring the product grid into the frame: the photographs are the point of
    // this capture.
    await tester.drag(find.byType(HomeScreen), const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 600));

    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/home-cold.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
