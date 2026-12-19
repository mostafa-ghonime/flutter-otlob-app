// The three banner subjects, one still each, so the drawing can be looked at
// without waiting for the clock to turn.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/state/banner_provider.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/promo_banner.dart';

// Every run writes into its own directory, named with the commit and the
// minute, so a still can never be mistaken for a newer build than it is: the
// previous version overwrote one fixed path, which is how a stale PNG got
// handed over as evidence.
final String _out = () {
  final commit = Process.runSync('git', <String>[
    'rev-parse',
    '--short',
    'HEAD',
  ]).stdout.toString().trim();
  final now = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  final stamp =
      '${now.year}${two(now.month)}${two(now.day)}-${two(now.hour)}${two(now.minute)}';
  return '/tmp/capture/subjects/$commit-$stamp';
}();

void main() {
  setUpAll(() async {
    Directory(_out).createSync(recursive: true);
    // ignore: avoid_print
    print('writing stills to $_out');
    final poppins = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
    await poppins.load();
  });

  for (var i = 0; i < 3; i++) {
    testWidgets('subject $i', (tester) async {
      tester.view.physicalSize = const Size(390, 300) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      final controller = BannerController(count: 3)
        ..goTo(i)
        ..hold();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [bannerProvider.overrideWith((ref) => controller)],
          child: MaterialApp(
            theme: AppTheme.light,
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: key,
              child: const ColoredBox(
                color: OtlobColors.paper,
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: PromoBanner(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File(
          '$_out/subject-$i.png',
        ).writeAsBytesSync(data!.buffer.asUint8List());
      });
    });
  }
}
