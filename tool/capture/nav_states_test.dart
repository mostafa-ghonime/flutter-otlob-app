// The destination bar, with the pointer on it: resting, hovered, selected, and
// pressed, so the three states can be compared where a reader meets them.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/icons/otlob_icon.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';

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

  Future<void> shoot(WidgetTester tester, GlobalKey key, String name) async {
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/nav/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> bar(
    WidgetTester tester,
    GlobalKey key,
    String name, {
    required int current,
    int? hoverTab,
    int? pressTab,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: Scaffold(
            backgroundColor: OtlobColors.paper,
            body: const SizedBox.expand(),
            bottomNavigationBar: AppBottomNav(
              currentIndex: current,
              onSelected: (_) {},
              cartCount: 2,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: Offset.zero);
    await tester.pump();
    if (hoverTab != null) {
      await pointer.moveTo(tester.getCenter(find.byType(OtlobIcon).at(hoverTab)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
    }
    if (pressTab != null) {
      await pointer.down(tester.getCenter(find.byType(OtlobIcon).at(pressTab)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }
    await shoot(tester, key, name);
    if (pressTab != null) {
      await pointer.up();
    }
    await pointer.removePointer();
  }

  testWidgets('bar states', (tester) async {
    tester.view.physicalSize = const Size(390, 200) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Directory('/tmp/nav').createSync(recursive: true);
    final key = GlobalKey();
    await bar(tester, key, 'a-resting', current: 0);
    await bar(tester, key, 'b-hover-orders', current: 0, hoverTab: 3);
    await bar(tester, key, 'c-press-orders', current: 0, pressTab: 3);
    await bar(tester, key, 'd-selected-orders', current: 3);
  });
}
