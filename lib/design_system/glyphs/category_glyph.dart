import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/mg_mark.dart';

/// The eight browse categories, drawn in the mark's own hand.
///
/// The weight is not chosen, it is inherited: the mark draws its letters at
/// stroke 76 on a 512 grid, so a glyph's stroke is that fraction of its size.
/// Every path is drawn on the mark's grid and scaled, so the geometry is the
/// same at the 24pt tile and the 40pt header, and a glyph cannot drift between
/// the two places it appears.
///
/// Each drawing is made for 24pt and checked there. A subject that cannot be
/// told apart at that size gets a simpler drawing, never a thinner stroke,
/// because thinning it is how a glyph stops belonging to the mark.
class CategoryGlyph extends StatelessWidget {
  const CategoryGlyph({
    required this.id,
    required this.size,
    this.color,
    super.key,
  });

  final String id;
  final double size;
  final Color? color;

  /// The ids that have a drawing of their own. Anything else would fall back
  /// to the house cup, which is a silent wrong picture, so the test holds this
  /// list against the catalog.
  static const Set<String> drawn = <String>{
    'frappuccino',
    'latte',
    'mocha',
    'macchiato',
    'matcha',
    'cake',
    'donuts',
    'salad',
    'burgers',
    'pizza',
    'sushi',
    'salads',
    'desserts',
  };

  /// The mark's letter stroke as a fraction of its box.
  static const double weight = MgGeometry.letterStroke / MgGeometry.box;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GlyphPainter(id: id, color: color ?? MgColors.ink),
      ),
    );
  }
}

/// The drawing for [id], on the mark's 0..1 grid.
///
/// Public so the geometry can be checked directly: a path that leaves its grid
/// is a glyph that will clip in a tile, and that is cheaper to prove on the path
/// than to see in a screenshot.
Path categoryGlyphPath(String id) {
  final path = Path();
  switch (id) {
    case 'frappuccino':
      // Tall and tapered with a domed lid and a straw: a blended drink is
      // served in a tall glass, and the height is what separates it from the
      // three cups beside it at 26 points.
      path
        ..moveTo(0.30, 0.40)
        ..lineTo(0.70, 0.40)
        ..lineTo(0.62, 0.92)
        ..lineTo(0.38, 0.92)
        ..close()
        ..moveTo(0.30, 0.40)
        ..quadraticBezierTo(0.50, 0.22, 0.70, 0.40)
        ..moveTo(0.54, 0.32)
        ..lineTo(0.72, 0.08);
    case 'latte':
      // Wide and low on a saucer, with a leaf poured in the surface: the
      // silhouette is a bowl, not a tumbler.
      path
        ..moveTo(0.22, 0.44)
        ..lineTo(0.78, 0.44)
        ..quadraticBezierTo(0.74, 0.80, 0.50, 0.80)
        ..quadraticBezierTo(0.26, 0.80, 0.22, 0.44)
        ..close()
        ..moveTo(0.16, 0.90)
        ..lineTo(0.84, 0.90)
        ..moveTo(0.42, 0.58)
        ..quadraticBezierTo(0.50, 0.50, 0.58, 0.58)
        ..quadraticBezierTo(0.50, 0.70, 0.42, 0.58);
    case 'mocha':
      // A mug with a handle and a cap of cream: the only one of the four with
      // a squared body.
      path
        ..moveTo(0.24, 0.40)
        ..lineTo(0.68, 0.40)
        ..lineTo(0.68, 0.84)
        ..lineTo(0.24, 0.84)
        ..close()
        ..moveTo(0.68, 0.50)
        ..quadraticBezierTo(0.88, 0.62, 0.68, 0.74)
        ..moveTo(0.26, 0.40)
        ..quadraticBezierTo(0.34, 0.26, 0.44, 0.38)
        ..quadraticBezierTo(0.52, 0.24, 0.60, 0.38)
        ..quadraticBezierTo(0.64, 0.34, 0.66, 0.40);
    case 'macchiato':
      // A small espresso cup: narrow and short, on a saucer with a rim. Size is
      // the tell, so this one is deliberately the smallest silhouette. The
      // spoon that used to sit beside it read as a stray slash at 26 points, so
      // the saucer's second line does the work instead.
      path
        ..moveTo(0.36, 0.46)
        ..lineTo(0.62, 0.46)
        ..lineTo(0.58, 0.76)
        ..lineTo(0.40, 0.76)
        ..close()
        ..moveTo(0.22, 0.86)
        ..lineTo(0.78, 0.86)
        ..moveTo(0.30, 0.94)
        ..lineTo(0.70, 0.94);
    case 'matcha':
      _cupPath(path);
      path
        ..moveTo(0.30, 0.30)
        ..quadraticBezierTo(0.50, 0.04, 0.70, 0.30)
        ..quadraticBezierTo(0.50, 0.34, 0.30, 0.30);
    case 'burgers':
      // A burger read as three strokes: a domed top bun, the patty line, and a
      // flatter bottom bun. At 26 points the lines are the whole drawing, so
      // nothing sits between them.
      path
        ..moveTo(0.18, 0.48)
        ..quadraticBezierTo(0.50, 0.16, 0.82, 0.48)
        ..lineTo(0.82, 0.52)
        ..moveTo(0.20, 0.62)
        ..lineTo(0.80, 0.62)
        ..moveTo(0.24, 0.74)
        ..quadraticBezierTo(0.50, 0.88, 0.76, 0.74);
    case 'pizza':
      // A slice: the crust along the bottom, two sides meeting at the point,
      // and three dots for the topping, because a plain triangle reads as a
      // warning sign at this size.
      path
        ..moveTo(0.50, 0.14)
        ..lineTo(0.86, 0.80)
        ..quadraticBezierTo(0.50, 0.90, 0.14, 0.80)
        ..close();
    case 'sushi':
      // A maki roll seen end on: the nori ring, the rice inside it, and the
      // filling as one dot, which is all that survives at 26 points.
      path.addArc(
        Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.34),
        0,
        math.pi * 2,
      );
      path.addArc(
        Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.20),
        0,
        math.pi * 2,
      );
    case 'salads':
      // The same bowl as 'salad', under the cuisine's plural id.
      path
        ..moveTo(0.16, 0.56)
        ..quadraticBezierTo(0.50, 0.94, 0.84, 0.56)
        ..lineTo(0.16, 0.56);
      for (final dx in <double>[-0.18, 0, 0.18]) {
        path
          ..moveTo(0.5 + dx, 0.50)
          ..quadraticBezierTo(0.5 + dx * 1.7, 0.30, 0.5 + dx * 2.0, 0.12);
      }
    case 'desserts':
      // A slice of cake with a candle's dot: the dessert the rail means, not
      // the cup that would have stood for a coffee shop.
      path
        ..moveTo(0.20, 0.80)
        ..lineTo(0.80, 0.80)
        ..lineTo(0.80, 0.46)
        ..lineTo(0.20, 0.64)
        ..close()
        ..moveTo(0.20, 0.64)
        ..lineTo(0.50, 0.52)
        ..lineTo(0.80, 0.46);
    case 'cake':
      path
        ..moveTo(0.22, 0.78)
        ..lineTo(0.78, 0.78)
        ..lineTo(0.78, 0.44)
        ..lineTo(0.22, 0.62)
        ..close();
    case 'donuts':
      path.addArc(
        Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.34),
        math.pi * 0.62,
        math.pi * 1.62,
      );
      path.addArc(
        Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.14),
        math.pi * 1.62,
        math.pi * 1.76,
      );
    case 'salad':
      path
        ..moveTo(0.16, 0.56)
        ..quadraticBezierTo(0.50, 0.94, 0.84, 0.56)
        ..lineTo(0.16, 0.56);
      for (final dx in <double>[-0.18, 0, 0.18]) {
        path
          ..moveTo(0.5 + dx, 0.50)
          ..quadraticBezierTo(0.5 + dx * 1.7, 0.30, 0.5 + dx * 2.0, 0.12);
      }
    default:
      _cupPath(path);
  }
  return path;
}

/// The filled marks: the only places a glyph is solid, because the mark itself
/// uses a solid dot and nothing else.
List<Offset> categoryGlyphDots(String id) => switch (id) {
  'macchiato' => const <Offset>[Offset(0.49, 0.52)],
  'cake' => const <Offset>[Offset(0.50, 0.28)],
  'desserts' => const <Offset>[Offset(0.50, 0.30)],
  'pizza' => const <Offset>[
    Offset(0.44, 0.60),
    Offset(0.58, 0.62),
    Offset(0.50, 0.74),
  ],
  'sushi' => const <Offset>[Offset(0.50, 0.50)],
  _ => const <Offset>[],
};

void _cupPath(Path path) {
  path
    ..moveTo(0.26, 0.42)
    ..lineTo(0.74, 0.42)
    ..lineTo(0.64, 0.88)
    ..lineTo(0.36, 0.88)
    ..close();
}

void _handlePath(Path path) {
  path
    ..moveTo(0.74, 0.50)
    ..quadraticBezierTo(0.94, 0.62, 0.72, 0.74);
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({required this.id, required this.color});

  final String id;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      // The canvas is scaled to the glyph's size, so the width is given in the
      // same normalized units as the path; multiplying by the size here would
      // scale it twice and draw a 24pt glyph with a 50pt pen.
      ..strokeWidth = CategoryGlyph.weight
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final fill = Paint()..color = color;

    canvas.save();
    canvas.scale(scale, scale);
    final path = categoryGlyphPath(id);
    for (final dot in categoryGlyphDots(id)) {
      // The macchiato's foam sits above the rim and is smaller than the mark's
      // dot, so it reads as foam rather than as the logo's dot dropped in.
      canvas.drawCircle(dot, id == 'macchiato' ? 0.055 : 0.07, fill);
    }
    canvas.drawPath(path, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.id != id || old.color != color;
}
