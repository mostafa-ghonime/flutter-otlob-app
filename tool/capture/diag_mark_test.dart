// A diagnostic, not a deliverable: the mark painted on a box of exactly its
// own size, so the box edge is visible against the ink and anything that
// overflows it shows.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/brand/mg_mark.dart';

void main() {
  setUpAll(() async {
    final icons = File(
      '/tmp/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    final loader = FontLoader('MaterialIcons')
      ..addFont(
        Future<ByteData>.value(
          ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync())),
        ),
      );
    await loader.load();
  });

  Future<void> shot(WidgetTester tester, Widget child, String name) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: const Color(0xFFFBF7F1),
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: ColoredBox(
                  // The box the mark is given, painted so its edge is visible.
                  color: const Color(0x22FF0000),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 8);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('/tmp/diag/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('mark boxes', (tester) async {
    Directory('/tmp/diag').createSync(recursive: true);
    for (final size in <double>[26, 40, 48]) {
      await shot(tester, MgMark(size: size), 'mark-$size');
      await shot(
        tester,
        MgMark(size: size, showRoute: false),
        'letters-$size',
      );
    }
  });
}
