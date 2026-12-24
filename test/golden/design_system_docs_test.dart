// The design system's documentation plates.
//
// Each image under docs/design-system/ is recorded here, from the app's own
// widgets and tokens, so the README cannot describe a system the code does not
// have. Nothing in these plates is drawn by hand: a colour is an OtlobColors
// field, a duration is an OtlobMotion field, a stroke width is MgGeometry, and
// the mark is the painter the app ships.
//
// Re-record after an intended change with:
//
//   flutter test test/golden/design_system_docs_test.dart --update-goldens

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';

/// Every plate is the same width, so the README reads as one document.
const Size _plate = Size(1200, 700);

Future<void> _loadFonts() async {
  final poppins = FontLoader('Poppins')
    ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
  await poppins.load();
}

/// A plate: the app's paper, one eyebrow, a headline that states the decision,
/// one line of purpose, then the content, then the file each value came from.
Widget _sheet({
  required String eyebrow,
  required String headline,
  required String purpose,
  required String source,
  required Widget content,
  Size size = _plate,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Material(
      color: OtlobColors.paper,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(56, 48, 56, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: OtlobType.label.copyWith(
                  color: OtlobColors.brandStrong,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: OtlobSpace.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Text(headline, style: OtlobType.display),
              ),
              const SizedBox(height: OtlobSpace.xs),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  purpose,
                  style: OtlobType.bodyMuted.copyWith(height: 1.55),
                ),
              ),
              const SizedBox(height: OtlobSpace.xxl),
              Expanded(child: content),
              const SizedBox(height: OtlobSpace.md),
              Row(
                children: [
                  Container(width: 24, height: 1, color: OtlobColors.line),
                  const SizedBox(width: OtlobSpace.xs),
                  Text(
                    source,
                    style: OtlobType.meta.copyWith(color: OtlobColors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// One frame of the mark's drawing: the painter the app ships, stopped at a
/// moment of its own spec, on the paper it is drawn on.
Widget _frame(Widget child) => Container(
  height: 200,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    color: OtlobColors.cream,
    border: Border.all(color: OtlobColors.line),
    borderRadius: BorderRadius.circular(OtlobRadius.card),
  ),
  child: child,
);

Widget _caption(String label, String text) => Padding(
  padding: const EdgeInsets.only(top: OtlobSpace.sm),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: OtlobType.label.copyWith(color: OtlobColors.ink),
      ),
      const SizedBox(height: 4),
      Text(
        text,
        style: OtlobType.meta.copyWith(
          color: OtlobColors.muted,
          height: 1.45,
        ),
      ),
    ],
  ),
);

void main() {
  setUpAll(_loadFonts);

  Future<void> record(
    WidgetTester tester,
    Widget plate,
    String name, {
    Size size = _plate,
    Future<void> Function(WidgetTester tester)? before,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(plate);
    await tester.pump(const Duration(milliseconds: 16));
    await before?.call(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/design-system/$name.png'),
    );
  }

  testWidgets('the mark, drawn from its geometry', (tester) async {
    // The spec's own beats, in spec time: the M draws 150-600, the route
    // travels 550-1300, the bowl sweeps 950-1400, the dot hops at 1460, the
    // bowl closes 1500-1700, one ring 1700-2050.
    // The mark's beats are fractions of one spec table, so a frame is a
    // moment of that table. Each arrival is read on the clock its own surface
    // gives it and the plate is recorded at 400 ms, which lands the four
    // lengths on the four moments the captions name:
    //   opening 3600 -> 0.11 of the draw, the M still inking
    //   firstLaunch 1600 -> 0.25, the route travelling
    //   screen 1000 -> 0.40, the hop and the close
    //   returning 900 -> 0.44, the ring
    const lengths = <MarkArrivalLength>[
      MarkArrivalLength.opening,
      MarkArrivalLength.firstLaunch,
      MarkArrivalLength.screen,
      MarkArrivalLength.returning,
    ];
    const labels = <String>[
      'The M',
      'The route',
      'The hop',
      'The ring',
    ];
    const captions = <String>[
      'One continuous stroke, from the baseline up and back. 76 units of ink.',
      'Out along the bottom, up the right side, the dot riding its tip.',
      'The bowl closes as the dot hops into the counter.',
      'One coral ring, once, as the bowl finishes.',
    ];

    await record(
      tester,
      _sheet(
        eyebrow: 'The mark',
        headline: 'The mark draws itself from its own geometry.',
        purpose:
            'One unit box, a thousand by a thousand, origin top left, y down. '
            'The letters and the route are separate paths, so the same painter '
            'serves the static mark, the lockup and the four-second splash.',
        source: 'lib/design_system/brand/mg_mark.dart',
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < lengths.length; i++) ...[
              if (i > 0) const SizedBox(width: OtlobSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _frame(
                      MgMarkArrival(size: 132, length: lengths[i]),
                    ),
                    _caption(labels[i], captions[i]),
                  ],
                ),
              ),
            ],
            const SizedBox(width: OtlobSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _frame(const MgMark(size: 132)),
                  _caption(
                    'At rest',
                    'What every screen keeps. Below 24 points the route and '
                    'dot are dropped and the letters carry the mark alone.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      'mark',
      before: (tester) async {
        await tester.pump(const Duration(milliseconds: 400));
      },
    );
  });
}
