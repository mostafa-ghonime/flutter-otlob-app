// Records the home banner advancing on its own, horizontally, so the turn and
// the time between slides can be watched rather than described.
//
//   flutter test tool/capture/banner_clip_test.dart
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:ui' show FontFeature;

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
import 'package:otlob_app/widgets/promo_banner.dart';

const Size _phone = Size(390, 844);
const String _out = '/tmp/capture/banner-frames';
const Duration _step = Duration(milliseconds: 25);

/// Whether the app's own clock is burned into the frame. On for evidence that
/// has to prove its own timing, off for anything a person will look at: a
/// debug overlay across the bottom of the screen reads as an unfinished app.
const bool _burnClock = false;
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

/// Milliseconds of app time recorded so far. Burned into the frame, so the
/// elapsed time in the picture can be read against the elapsed time in the
/// file and a stretched encode cannot pass as a slow app.
final ValueNotifier<int> _appMs = ValueNotifier<int>(0);

Future<void> _record(WidgetTester tester, int frames) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(_step);
    _appMs.value += _step.inMilliseconds;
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

  testWidgets('records the banner turning on its own', (tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cart = CartModel()
      ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => cart),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 17, 9, 30)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: _key,
            child: ColoredBox(
              color: OtlobColors.paper,
              child: Stack(
                children: <Widget>[
                  const Material(
                    color: Colors.transparent,
                    child: HomeScreen(),
                  ),
                  // The clock. Read it at any frame and compare with the
                  // timecode: if the number and the timecode agree, the clip
                  // is real time; if the number is behind, the encode is
                  // stretched and the clip is lying about the app.
                  if (_burnClock)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Container(
                          color: const Color(0xCC16233A),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          alignment: Alignment.center,
                          child: ValueListenableBuilder<int>(
                            valueListenable: _appMs,
                            builder: (context, ms, _) => Text(
                              'app time ${(ms / 1000).toStringAsFixed(2)}s',
                              style: const TextStyle(
                                // The harness loads Poppins; a style with no
                                // family falls back to a font that is not in the
                                // test bundle and renders as boxes.
                                fontFamily: 'Poppins',
                                color: Color(0xFFFBF7F1),
                                fontSize: 15,
                                fontFeatures: <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );

    // Thirty seconds of real time at 40fps: two full turns of the banner, so
    // the clip shows the rhythm rather than a single change, then a finger, so
    // it also shows that a drag takes over.
    //
    // Frames are stepped 25ms apart and must be played back at 40fps. The first
    // version of this harness stepped 25ms and was encoded at 10fps, which
    // stretched the clip four times: a banner that turns every five seconds
    // looked like it turned every twenty, and that was reported as an app
    // defect until the arithmetic was checked.
    await _record(tester, 1160);
    await tester.fling(find.byType(PromoBanner), const Offset(-160, 0), 900);
    await _record(tester, 40);
  });
}
