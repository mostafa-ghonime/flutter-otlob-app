// Records the splash: the monogram arriving over its own four seconds.
//
//   flutter test test/capture/splash_clip_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/screens/splash/splash_screen.dart';
import 'package:otlob_app/theme/app_theme.dart';

const Size _phone = Size(390, 844);
String _frames = '/tmp/capture/splash-frames';
const Duration _step = Duration(milliseconds: 25);
final GlobalKey _key = GlobalKey();

int _frame = 0;

Future<void> _loadFonts() async {
  final poppins = FontLoader('Poppins')
    ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
  await poppins.load();
}

Future<void> _write(WidgetTester tester) async {
  final boundary =
      _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  _frame += 1;
  File(
    '$_frames/${_frame.toString().padLeft(4, '0')}.png',
  ).writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  setUpAll(() async {
    debugPaintBaselinesEnabled = false;
    debugPaintSizeEnabled = false;
    Directory(_frames).createSync(recursive: true);
    for (final entity in Directory(_frames).listSync()) {
      entity.deleteSync();
    }
    await _loadFonts();
  });

  testWidgets('records the full arrival', (tester) async {
    _frames = '/tmp/capture/splash-frames';
    _frame = 0;
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // The splash opens the app when the arrival finishes, so the recorder
    // needs a router with somewhere to go.
    final router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => RepaintBoundary(
            key: _key,
            child: const ColoredBox(
              color: OtlobColors.paper,
              child: SplashScreen(
                holdFor: Duration(days: 1),
                mode: SplashMode.full,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const ColoredBox(
            color: OtlobColors.paper,
            child: SizedBox.expand(),
          ),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const ColoredBox(
            color: OtlobColors.paper,
            child: SizedBox.expand(),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: router,
        ),
      ),
    );
    // 4.2s at 40fps covers the whole arrival plus the settled mark.
    for (var i = 0; i < 168; i++) {
      await tester.pump(_step);
      await tester.runAsync(() => _write(tester));
    }
  });

  testWidgets('records the short arrival', (tester) async {
    _frames = '/tmp/capture/splash-compact-frames';
    _frame = 0;
    Directory(_frames).createSync(recursive: true);
    for (final entity in Directory(_frames).listSync()) {
      entity.deleteSync();
    }
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => RepaintBoundary(
            key: _key,
            child: const ColoredBox(
              color: OtlobColors.paper,
              child: SplashScreen(
                holdFor: Duration(days: 1),
                mode: SplashMode.compact,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const ColoredBox(
            color: OtlobColors.paper,
            child: SizedBox.expand(),
          ),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const ColoredBox(
            color: OtlobColors.paper,
            child: SizedBox.expand(),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: router,
        ),
      ),
    );
    // 1.6s at 40fps: the whole short arrival, plus the settled mark.
    for (var i = 0; i < 64; i++) {
      await tester.pump(_step);
      await tester.runAsync(() => _write(tester));
    }
  });
}
