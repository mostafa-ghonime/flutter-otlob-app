// The icon states, caught one at a time: resting, hover, pressed, selected.
// The pointer is a real mouse pointer in the test, so the state in the picture
// is the state the app gives a real pointer.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/live_icon.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/design_system/icons/otlob_icon.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/theme/app_theme.dart';

void main() {
  setUpAll(() async {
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

  Future<void> shoot(WidgetTester tester, GlobalKey key, String name) async {
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/icons/$name.png')
          .writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> states(
    WidgetTester tester,
    String name,
    Widget Function(Color? color) build, {
    bool selected = false,
  }) async {
    final key = GlobalKey();
    Widget shell({required bool isSelected}) {
      return MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: OtlobColors.paper,
            child: Center(
              child: SizedBox(
                width: 120,
                height: 120,
                child: Center(
                  child: LiveIcon(
                    selected: isSelected,
                    // The mark the set's own rule names: a full-opacity outline
                    // plus a coral dot, so selection never rides on colour.
                    selectedMark: true,
                    // The sheet shows what selection looks like on the app's
                    // own surfaces: the darker coral for an icon that has no
                    // ground of its own, which is the state the tab bar and the
                    // category rail both end up drawing.
                    selectedColor: OtlobColors.ink,
                    builder: build,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(shell(isSelected: selected));
    await tester.pump(const Duration(milliseconds: 300));
    await shoot(tester, key, '$name-0');

    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: Offset.zero);
    await tester.pump();
    await pointer.moveTo(tester.getCenter(find.byType(LiveIcon)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    await shoot(tester, key, '$name-1');

    // Two frames: the first one applies the pressed state, the second one lets
    // the scale it asks for finish, so the still is the press itself and not
    // the frame before it.
    await pointer.down(tester.getCenter(find.byType(LiveIcon)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await shoot(tester, key, '$name-2');

    await pointer.up();
    await tester.pump(const Duration(milliseconds: 600));
    await pointer.moveTo(const Offset(1, 1));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(shell(isSelected: true));
    await tester.pump(const Duration(milliseconds: 400));
    await shoot(tester, key, '$name-3');
    await pointer.removePointer();
  }

  testWidgets('icon states', (tester) async {
    tester.view.physicalSize = const Size(120, 120) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Directory('/tmp/icons').createSync(recursive: true);

    for (final kind in <IconKind>[
      IconKind.home,
      IconKind.search,
      IconKind.cart,
      IconKind.bell,
      IconKind.heart,
      IconKind.bag,
      IconKind.profile,
      IconKind.filter,
      IconKind.share,
      IconKind.plus,
    ]) {
      await states(
        tester,
        'kind-${kind.name}',
        (color) => OtlobIcon(kind: kind, size: 30, color: color ?? OtlobColors.ink),
      );
    }

    for (final id in <String>[
      'frappuccino',
      'latte',
      'mocha',
      'macchiato',
      'matcha',
      'cake',
      'donuts',
      'salad',
    ]) {
      await states(
        tester,
        'glyph-$id',
        (color) => CategoryGlyph(id: id, size: 34, color: color),
      );
    }
  });
}
