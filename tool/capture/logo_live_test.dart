// The mark answering a pointer: still, then the arrival it plays, then the
// press. One frame per beat, so the interaction can be read as a strip.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/brand/live_logo.dart';
import 'package:otlob_app/design_system/brand/logo.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/theme/app_theme.dart';

void main() {
  setUpAll(() async {
    final poppins = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
    await poppins.load();
  });

  testWidgets('mark answers the pointer', (tester) async {
    tester.view.physicalSize = const Size(390, 120) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Directory('/tmp/logo').createSync(recursive: true);

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          // The test binding reports animations as disabled; a phone does not,
          // and this strip is what a phone shows.
          data: const MediaQueryData(disableAnimations: false),
          child: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: OtlobColors.paper,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const LiveLogo(size: LogoSize.card),
                  const SizedBox(width: 14),
                  Text('Burger House', style: AppTheme.light.textTheme.titleLarge),
                ],
              ),
            ),
          ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    Future<void> shoot(String name) async {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File('/tmp/logo/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    await shoot('t-0000');
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: Offset.zero);
    await tester.pump();
    await pointer.moveTo(tester.getCenter(find.byType(LiveLogo)));
    await tester.pump();
    // Every 40 ms, so the drawing's real length is measured rather than
    // assumed from the length it was asked for.
    var elapsed = 0;
    for (final step in <int>[40, 40, 40, 40, 40, 40, 40, 40, 60, 100, 100, 200, 200]) {
      await tester.pump(Duration(milliseconds: step));
      elapsed += step;
      await shoot('t-${elapsed.toString().padLeft(4, '0')}');
    }
    await pointer.down(tester.getCenter(find.byType(LiveLogo)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    await shoot('t-press');
    await pointer.up();
    await pointer.removePointer();
  });
}
