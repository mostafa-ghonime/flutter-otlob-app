// The glyphs are the app's own drawings, so what can go wrong is geometric: a
// path that leaves its grid, a category with no drawing of its own, or a stroke
// that has stopped being the mark's weight. All three are proved here rather
// than eyeballed in a screenshot.
import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/brand/mg_mark.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';

void main() {
  test('the weight is the mark\'s own', () {
    expect(
      CategoryGlyph.weight,
      closeTo(MgGeometry.letterStroke / MgGeometry.box, 1e-9),
    );
    // 76 on a 1000 box.
    expect(CategoryGlyph.weight, closeTo(0.076, 1e-9));
  });

  test('every catalog category has a drawing of its own', () {
    final ids = Catalog.categories.map((c) => c.id).toList();
    expect(ids, hasLength(8));
    // The home rail is the cuisine set, and it is held to the same rule: a
    // chip whose glyph is missing falls back to the house cup, which is a
    // silently wrong picture rather than a failure.
    final cuisines = Catalog.cuisines.map((c) => c.id).toList();
    expect(cuisines, hasLength(5));
    for (final id in <String>[...ids, ...cuisines]) {
      expect(
        CategoryGlyph.drawn,
        contains(id),
        reason:
            '$id would fall back to the house cup, which is a silently '
            'wrong picture rather than a failure',
      );
    }
  });

  test('no path leaves its grid, and none is empty', () {
    final half = CategoryGlyph.weight / 2;
    for (final id in CategoryGlyph.drawn) {
      final path = categoryGlyphPath(id);
      expect(path.getBounds().isEmpty, isFalse, reason: '$id draws nothing');
      final bounds = path.getBounds();
      // A stroke is centred on its path, so the ink reaches half a stroke past
      // the geometry; inside that allowance nothing may cross the grid.
      expect(
        bounds.left,
        greaterThanOrEqualTo(half - 1e-6),
        reason: '$id crosses the left edge',
      );
      expect(
        bounds.top,
        greaterThanOrEqualTo(half - 1e-6),
        reason: '$id crosses the top edge',
      );
      expect(
        bounds.right,
        lessThanOrEqualTo(1 - half + 1e-6),
        reason: '$id crosses the right edge',
      );
      expect(
        bounds.bottom,
        lessThanOrEqualTo(1 - half + 1e-6),
        reason: '$id crosses the bottom edge',
      );
    }
  });

  test('filled dots stay inside the grid too', () {
    for (final id in CategoryGlyph.drawn) {
      for (final dot in categoryGlyphDots(id)) {
        expect(dot.dx - 0.07, greaterThanOrEqualTo(0), reason: '$id dot left');
        expect(dot.dx + 0.07, lessThanOrEqualTo(1), reason: '$id dot right');
        expect(dot.dy - 0.07, greaterThanOrEqualTo(0), reason: '$id dot top');
        expect(dot.dy + 0.07, lessThanOrEqualTo(1), reason: '$id dot bottom');
      }
    }
  });
}
