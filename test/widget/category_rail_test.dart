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
          // A phone's width: without it the row is as wide as its own content
          // and there is nothing to scroll.
          child: SizedBox(
            width: 360,
            child: CategoryRail(
              categories: Catalog.categories,
              onTap: onTap ?? (_) {},
            ),
          ),
        ),
      ),
    ),
  );
}

double _offset(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .pixels;

void main() {
  testWidgets('the row stays where it is put', (tester) async {
    await tester.pumpWidget(_rail());
    await tester.pump(const Duration(milliseconds: 100));
    final start = _offset(tester);
    await tester.pump(const Duration(seconds: 3));
    // The drift belongs to the Brands band now. A rail that moves on its own
    // hands the reader a tile that slides out from under a finger, and it is
    // what made the first tile read as disabled at the edge.
    expect(_offset(tester), start);
  });

  testWidgets('a drag moves the row and it comes to rest on a tile', (
    tester,
  ) async {
    await tester.pumpWidget(_rail());
    await tester.pump(const Duration(seconds: 1));
    await tester.drag(find.byType(CategoryRail), const Offset(-300, 0));
    await tester.pumpAndSettle();
    final resting = _offset(tester);
    expect(resting, greaterThan(0));

    // The row rests on a tile's left edge rather than wherever the momentum
    // ran out, so no tile is left cut in half at the edge.
    final tiles = find.byType(CategorySquareTile);
    final rail = tester.getTopLeft(find.byType(CategoryRail)).dx;
    final edges = <double>[
      for (var i = 0; i < 4; i++) tester.getTopLeft(tiles.at(i)).dx - rail,
    ];
    expect(
      edges.any((edge) => (edge + resting).abs() < 1.5),
      isTrue,
      reason: 'resting at $resting is not a tile edge ($edges)',
    );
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
