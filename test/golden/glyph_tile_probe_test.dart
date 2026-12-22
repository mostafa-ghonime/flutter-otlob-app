// Probe, not a shipped golden: the drawn category mark at tile size.
//
// The object set was dropped, so the tile falls back to the category's drawing.
// Those drawings were made for 24pt inside a chip. This records them on the real
// tile tint at the sizes it is actually drawn at: 26 in a list row, 51 in the
// rail and the bento's small cells, and full bleed at 100.
//
//   flutter test test/golden/glyph_tile_probe_test.dart --update-goldens

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/brand/category_tint.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';

import '../support/harness.dart';

const List<String> _ids = <String>[
  'burgers',
  'pizza',
  'donuts',
  'cake',
  'salad',
  'sushi',
  'desserts',
  'latte',
  'frappuccino',
  'mocha',
  'macchiato',
  'matcha',
  'salads',
];

Widget _tile(String id, double glyph) {
  return Container(
    width: 100,
    height: 100,
    alignment: Alignment.center,
    color: CategoryTint.of(id),
    child: CategoryGlyph(id: id, size: glyph),
  );
}

void main() {
  testWidgets('the drawn mark on the tile tint, at 26, 51 and 100', (tester) async {
    tester.view.physicalSize = const Size(13 * 106 + 16, 340);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrapScreen(
        Scaffold(
          backgroundColor: const Color(0xFFFFFFFF),
          body: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(children: <Widget>[for (final String id in _ids) _tile(id, 26)]),
                const SizedBox(height: 8),
                Row(children: <Widget>[for (final String id in _ids) _tile(id, 51)]),
                const SizedBox(height: 8),
                Row(children: <Widget>[for (final String id in _ids) _tile(id, 100)]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/glyph-tile-probe.png'),
    );
  });
}
