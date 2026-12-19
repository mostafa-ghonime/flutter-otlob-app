// Records the style-gate clip from the real widget tree, with no browser in
// the loop: the app is pumped at a phone size, frames are written to disk on a
// fixed clock, and tool/make_clip.sh turns them into an mp4.
//
//   flutter test test/capture/gate_clip_test.dart
//
// The photographs are bundled assets and the icon font is loaded from the SDK,
// so the frames carry the app's own type and pictures rather than boxes. Every
// scene is long enough to be watched rather than glimpsed: splash 0.8s, the
// motion section 4s, home 3.6s across two positions.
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
import 'package:otlob_app/screens/gallery/motion_demo.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/splash/splash_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

const Size _phone = Size(390, 844);
const String _out = '/tmp/capture/frames';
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

Future<void> _write(WidgetTester tester, String dir) async {
  final boundary =
      _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  _frame += 1;
  File(
    '$dir/${_frame.toString().padLeft(4, '0')}.png',
  ).writeAsBytesSync(data!.buffer.asUint8List());
}

/// [frames] frames at 20fps, each written to disk.
Future<void> _record(WidgetTester tester, int frames) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(_step);
    await tester.runAsync(() => _write(tester, _out));
  }
}

/// Gives the bundled pictures real time to decode: a fake-async pump never
/// resolves an image, so the frame would show empty boxes instead.
Future<void> _decodeImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 600)),
  );
}

/// The gallery's motion section as it reads on the page: the heading, the
/// line that names the four motions, the set itself, and the timings it runs
/// on. The recorder frames it the way the page does, then keeps the camera
/// still while the section plays.
class _MotionScene extends StatelessWidget {
  const _MotionScene();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OtlobColors.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Motion', style: OtlobType.section),
              const SizedBox(height: 4),
              const Text(
                'Stagger rise, number roll, badge pop, and the ring landing',
                style: OtlobType.meta,
              ),
              const SizedBox(height: 28),
              const MotionDemo(),
              const Spacer(),
              Text(
                'Stagger 55ms a row, rise 240ms, roll 130ms, ring 2px with a '
                '4px halo. Every one collapses when the platform asks for '
                'reduced motion.',
                style: OtlobType.meta.copyWith(color: OtlobColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _app(Widget child, {CartModel? cart}) {
  return ProviderScope(
    overrides: [
      cartProvider.overrideWith((ref) => cart ?? CartModel()),
      // One hour for the whole clip, so the greeting cannot change with the
      // wall clock between two recordings.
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
          // A Material above the frame, so a TextField inside a screen that is
          // pumped on its own has the ancestor it needs.
          child: Material(color: Colors.transparent, child: child),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    // The frames are for a person to judge, so the debug overlays that draw
    // baselines and layout boxes are off.
    debugPaintBaselinesEnabled = false;
    debugPaintSizeEnabled = false;
    debugPaintPointersEnabled = false;
    debugRepaintRainbowEnabled = false;
    // The ring is keyboard-only by design, so the recorder has to be a
    // keyboard: without this the focus state is real but never painted.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    Directory(_out).createSync(recursive: true);
    for (final entity in Directory(_out).listSync()) {
      entity.deleteSync();
    }
    await _loadFonts();
  });

  testWidgets('records the splash, the motion section and home', (
    tester,
  ) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Splash, 0.8s: the wordmark, the underline drawing itself left to right,
    // the tagline fading in behind it.
    await tester.pumpWidget(
      _app(const SplashScreen(holdFor: Duration(days: 1))),
    );
    await _decodeImages(tester);
    await _record(tester, 36);

    // The motion set, 4.4s: the order states arriving in a stagger, the total
    // rolling on each step, the badge popping, the ring landing on the button.
    await tester.pumpWidget(_app(const _MotionScene()));
    await _decodeImages(tester);
    await _record(tester, 116);

    // A press and a release on the same button, so the press feedback is in
    // the clip and not only in the code.
    final press = await tester.startGesture(
      tester.getCenter(find.text('Place order')),
    );
    await _record(tester, 8);
    await press.up();
    await _record(tester, 36);

    // Home, 3s: the top arriving, the banner turning over, then the cards as
    // the page is scrolled.
    final cart = CartModel()
      ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2);
    await tester.pumpWidget(_app(const HomeScreen(), cart: cart));
    await tester.pump(const Duration(milliseconds: 60));
    await _decodeImages(tester);
    await _record(tester, 48);
    // The page moving, in small steps, so the cards arrive on the way down
    // instead of appearing between two frames.
    final scrollable = find.byType(Scrollable).first;
    for (var i = 0; i < 12; i++) {
      await tester.drag(scrollable, const Offset(0, -45));
      await _record(tester, 4);
    }
    await _record(tester, 32);
  });
}
