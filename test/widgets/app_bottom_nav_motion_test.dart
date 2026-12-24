// The bar's disc travels between destinations; it does not jump.
//
// This is the motion the bar was designed around: one raised disc with a
// position, moving on a spring that overshoots once and settles. A screenshot
// cannot show it and a video of the web build drops the frames that carry it,
// so the measurement lives here: pump the bar, change the destination, and read
// where the disc actually is a third of the way through, at the overshoot and
// at rest.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';

/// The disc is the only 42 by 42 positioned box in the bar.
double discLeft(WidgetTester tester) {
  final positioned = tester.widgetList<Positioned>(
    find.byWidgetPredicate(
      (w) => w is Positioned && w.width == 42 && w.height == 42,
    ),
  );
  expect(positioned, isNotEmpty, reason: 'the disc is not in the bar');
  return positioned.first.left!;
}

Future<void> pumpBar(WidgetTester tester, int index, void Function(int) onTap) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 390,
            child: AppBottomNav(
              currentIndex: index,
              cartCount: 0,
              onSelected: onTap,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the disc travels from one destination to the next', (
    tester,
  ) async {
    await pumpBar(tester, 0, (_) {});
    await tester.pumpAndSettle();

    final double home = discLeft(tester);
    // The bar is 390 - 2 * 14 = 362 wide, five items of 72.4, so one
    // destination is 72.4 to the right of the last.
    const double step = (390 - 2 * 14) / 5;

    await pumpBar(tester, 1, (_) {});
    await tester.pump(); // the rebuild that starts the travel
    final double atStart = discLeft(tester);
    expect(
      (atStart - home).abs(),
      lessThan(step * 0.1),
      reason: 'the disc jumped at the moment of the tap',
    );

    await tester.pump(const Duration(milliseconds: 150));
    final double mid = discLeft(tester);
    expect(
      mid,
      greaterThan(home + step * 0.2),
      reason: 'the disc has not left the first destination',
    );
    expect(
      mid,
      lessThan(home + step * 1.15),
      reason: 'the disc has already arrived: it is not travelling',
    );

    await tester.pump(const Duration(milliseconds: 600));
    final double rest = discLeft(tester);
    expect(
      (rest - (home + step)).abs(),
      lessThan(step * 0.02),
      reason: 'the disc did not settle on the destination it was sent to',
    );
  });

  testWidgets('the disc overshoots on the way, then settles back', (
    tester,
  ) async {
    await pumpBar(tester, 0, (_) {});
    await tester.pumpAndSettle();
    final double home = discLeft(tester);
    const double step = (390 - 2 * 14) / 5;

    await pumpBar(tester, 1, (_) {});
    await tester.pump();
    // easeOutBack peaks just past the destination around two thirds through.
    double furthest = home;
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 25));
      furthest = furthest > discLeft(tester) ? furthest : discLeft(tester);
    }
    expect(
      furthest,
      greaterThan(home + step),
      reason: 'the disc arrived without overshooting: it has lost its weight',
    );
  });

  testWidgets('under reduced motion the disc is simply at its destination', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 390,
                child: AppBottomNav(
                  currentIndex: 0,
                  cartCount: 0,
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final double home = discLeft(tester);
    const double step = (390 - 2 * 14) / 5;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 390,
                child: AppBottomNav(
                  currentIndex: 1,
                  cartCount: 0,
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect((discLeft(tester) - (home + step)).abs(), lessThan(0.5));
  });
}
