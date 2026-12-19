import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/category_chip.dart';
import 'package:otlob_app/widgets/category_rail.dart';

/// The rail on its own, with the platform's reduced-motion setting as the
/// caller asks for it. The rest of the suite runs with motion reduced; this is
/// the one place the drift is allowed to run, and the clock is driven by hand.
Widget _rail({bool reduce = false, ValueChanged<CategoryItem>? onTap}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Scaffold(
        body: Center(
          child: CategoryRail(
            categories: Catalog.categories,
            onTap: onTap ?? (_) {},
          ),
        ),
      ),
    ),
  );
}

double _offset(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

void main() {
  testWidgets('the row drifts on its own, slowly', (tester) async {
    await tester.pumpWidget(_rail());
    await tester.pump(const Duration(milliseconds: 100));
    final start = _offset(tester);
    await tester.pump(const Duration(seconds: 2));
    final moved = _offset(tester) - start;
    // Two seconds at the drift's 14 points per second. The window is wide
    // because the speed eases up from a standing start, and narrow enough that
    // a row that has stalled or bolted fails here.
    expect(moved, greaterThan(10));
    expect(moved, lessThan(30));
  });

  testWidgets('a finger on the row stops it, and it eases back after', (
    tester,
  ) async {
    await tester.pumpWidget(_rail());
    await tester.pump(const Duration(seconds: 1));
    final before = _offset(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(CategoryRail)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    final held = _offset(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(_offset(tester), closeTo(held, 0.5));
    await finger.up();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(_offset(tester), greaterThan(before));
  });

  testWidgets('reduced motion keeps the row still', (tester) async {
    await tester.pumpWidget(_rail(reduce: true));
    await tester.pump(const Duration(seconds: 2));
    expect(_offset(tester), 0);
  });

  testWidgets('a tile is as wide as its own name', (tester) async {
    await tester.pumpWidget(_rail(reduce: true));
    final tiles = find.byType(CategorySquareTile);
    final widths = <double>[
      for (var i = 0; i < 4; i++) tester.getSize(tiles.at(i)).width,
    ];
    // Four different names, four different widths, none of them narrower than
    // the frame's square.
    expect(widths.toSet().length, greaterThan(1));
    expect(widths.every((w) => w >= CategorySquareTile.minWidth), isTrue);
  });
}
