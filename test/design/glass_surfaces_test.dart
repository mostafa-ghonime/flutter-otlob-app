// The glass sweep: every surface in the app that blurs what is behind it.
//
// A glass surface has one job that can be tested without a photograph and
// without an opinion: it has to change colour when what is behind it changes,
// and it must not wash out to white when the page behind it is bright. The bar
// failed both, because its filter multiplied every channel and clipped anything
// light to 255 - the capsule was painting itself white. This test renders each
// glass surface over black and over white and reads the pixels, so the same
// mistake cannot come back through a copied recipe.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/glass.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/scene/scene_material.dart';

/// The mean colour of a rectangle of the rendered tree, over a background of
/// [behind].
Future<List<int>> meanOver(
  WidgetTester tester,
  Widget surface, {
  required Color behind,
  required Size size,
  required Rect sample,
}) async {
  final GlobalKey key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: SizedBox(
            width: size.width,
            height: size.height,
            // Material, not a plain coloured box: the bar's marks are ink, and
            // ink needs a material ancestor. The colour is the background the
            // glass is measured against.
            child: Material(color: behind, child: surface),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final RenderRepaintBoundary boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  late List<int> mean;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage();
    final ByteData? data =
        await image.toByteData();
    final int width = image.width;
    final Uint8List bytes = data!.buffer.asUint8List();
    int r = 0;
    int g = 0;
    int b = 0;
    int n = 0;
    for (int y = sample.top.toInt(); y < sample.bottom.toInt(); y++) {
      for (int x = sample.left.toInt(); x < sample.right.toInt(); x++) {
        final int i = (y * width + x) * 4;
        r += bytes[i];
        g += bytes[i + 1];
        b += bytes[i + 2];
        n++;
      }
    }
    mean = <int>[r ~/ n, g ~/ n, b ~/ n];
  });
  return mean;
}

int distance(List<int> a, List<int> b) =>
    (a[0] - b[0]).abs() + (a[1] - b[1]).abs() + (a[2] - b[2]).abs();

void main() {
  matrixTests();

  testWidgets('the bar lets the page behind it through', (
    tester,
  ) async {
    const Size size = Size(390, 200);
    // The capsule sits at the foot: inset 14, air 10, height 70.
    const Rect sample = Rect.fromLTRB(120, 200 - 62, 340, 200 - 26);
    Widget bar() => const Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 390,
            child: AppBottomNav(currentIndex: 0, cartCount: 0, onSelected: _noop),
          ),
        );

    final List<int> dark =
        await meanOver(tester, bar(), behind: const Color(0xFF101418), size: size, sample: sample);
    final List<int> light =
        await meanOver(tester, bar(), behind: const Color(0xFFFDFAF6), size: size, sample: sample);

    expect(
      distance(dark, light),
      greaterThan(30),
      reason: 'the capsule is the same colour over black and over white: it is '
          'not glass, it is a sticker',
    );
    // Over a bright page a glass bar is milky, never pure white.
    expect(
      light[0] >= 255 && light[1] >= 255 && light[2] >= 255,
      isFalse,
      reason: 'the capsule clipped to white over a bright page',
    );
  });

  testWidgets('the scene glass is clear at its right end and solid where the '
      'words are', (tester) async {
    const Size size = Size(320, 180);
    Widget glass() => const Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: EdgeInsets.all(10),
            child: SizedBox(
              width: 300,
              height: 160,
              child: SceneGlass(child: SizedBox.expand()),
            ),
          ),
        );

    // The pane thins to 30% alpha at its right end, and is 94% solid at its
    // left, where the words sit. Both are deliberate; the test holds them.
    const Rect right = Rect.fromLTRB(250, 70, 300, 110);
    const Rect left = Rect.fromLTRB(20, 70, 70, 110);

    final List<int> darkRight =
        await meanOver(tester, glass(), behind: const Color(0xFF101418), size: size, sample: right);
    final List<int> lightRight =
        await meanOver(tester, glass(), behind: const Color(0xFFFDFAF6), size: size, sample: right);
    final List<int> darkLeft =
        await meanOver(tester, glass(), behind: const Color(0xFF101418), size: size, sample: left);
    final List<int> lightLeft =
        await meanOver(tester, glass(), behind: const Color(0xFFFDFAF6), size: size, sample: left);

    expect(
      distance(darkRight, lightRight),
      greaterThan(20),
      reason: 'the clear end of the pane does not show what is behind it',
    );
    expect(
      distance(darkLeft, lightLeft),
      lessThan(distance(darkRight, lightRight)),
      reason: 'the end that carries the words is not more solid than the clear '
          'end, so the words sit on whatever is behind them',
    );
  });
}

void _noop(int _) {}

/// The matrix itself, tested as arithmetic: this is the part that was wrong.
///
/// The first recipe multiplied every channel by 1.5 and subtracted a constant,
/// so a cream page (250, 248, 245) came out at (363, 362, 355) and clipped to
/// white. A saturation matrix keeps luminance, so a light page stays light
/// without being pushed past white, and a grey stays grey.
List<double> applyMatrix(List<double> m, List<double> rgb) => <double>[
      for (int row = 0; row < 3; row++)
        m[row * 5] * rgb[0] +
            m[row * 5 + 1] * rgb[1] +
            m[row * 5 + 2] * rgb[2] +
            m[row * 5 + 4],
    ];

void matrixTests() {
  test('the glass matrix does not clip a bright page to white', () {
    for (final List<double> page in <List<double>>[
      <double>[255, 255, 255],
      <double>[253, 250, 246], // the cream the app is drawn on
      <double>[250, 248, 245],
      <double>[240, 236, 230],
    ]) {
      final List<double> out = applyMatrix(glassSaturationMatrix, page);
      for (final double channel in out) {
        expect(
          channel,
          lessThan(258),
          reason: 'a page of $page was pushed to $out: the glass is painting '
              'itself white instead of showing what is behind it',
        );
      }
    }
  });

  test('the glass matrix keeps a grey grey', () {
    for (final double v in <double>[16, 64, 128, 200]) {
      final List<double> out =
          applyMatrix(glassSaturationMatrix, <double>[v, v, v]);
      for (final double channel in out) {
        expect((channel - v).abs(), lessThan(1.5),
            reason: 'grey $v came out as $out');
      }
    }
  });

  test('the glass matrix still lifts colour', () {
    final List<double> warm =
        applyMatrix(glassSaturationMatrix, <double>[200, 120, 60]);
    expect(warm[0] - warm[2], greaterThan(140),
        reason: 'a warm colour lost its warmth: $warm');
  });
}
