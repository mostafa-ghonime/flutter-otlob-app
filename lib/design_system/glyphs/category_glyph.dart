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
/// The share of its stage a drawn mark takes when the mark is the only
/// picture on it: the empty-state stage stands its mark at 118 in a 168 square,
/// which is 0.70. A tile that shows a mark instead of a photograph takes the
/// same share, so the mark fills the stage rather than sitting small in the
/// middle of it. The stroke is the glyph's own, a fraction of its size, so a
/// bigger mark is also the house weight.
const double kMarkShare = 0.70;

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
      // A mug that narrows towards its foot, with a handle and two humps of
      // cream over the rim. The body used to be a rectangle, and a rectangle
      // with a handle on it reads as a box with a handle: the taper and the
      // saucer are what make it a cup, and the cream is what makes it a mocha
      // rather than the espresso beside it.
      path
        ..moveTo(0.26, 0.42)
        ..lineTo(0.66, 0.42)
        ..lineTo(0.60, 0.82)
        ..lineTo(0.32, 0.82)
        ..close()
        ..moveTo(0.66, 0.50)
        ..quadraticBezierTo(0.86, 0.60, 0.64, 0.72)
        ..moveTo(0.26, 0.42)
        ..quadraticBezierTo(0.34, 0.26, 0.45, 0.40)
        ..quadraticBezierTo(0.55, 0.24, 0.66, 0.42)
        ..moveTo(0.22, 0.90)
        ..lineTo(0.74, 0.90);
    case 'macchiato':
      // A small espresso cup with a handle, on one saucer line. It was a
      // tapered glass with a dot in it and a line under the base, which is the
      // drawing of a cocktail: a straight-sided glass with something in it and
      // a stem beneath. A cup has a handle and a rounded body, and that is what
      // tells it apart at 26 points.
      path
        ..moveTo(0.30, 0.48)
        ..lineTo(0.66, 0.48)
        ..quadraticBezierTo(0.64, 0.74, 0.48, 0.74)
        ..quadraticBezierTo(0.32, 0.74, 0.30, 0.48)
        ..close()
        ..moveTo(0.66, 0.54)
        ..quadraticBezierTo(0.80, 0.62, 0.64, 0.70)
        ..moveTo(0.22, 0.86)
        ..lineTo(0.74, 0.86);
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
      // A maki roll seen end on: the nori as a rounded square with the rice
      // inside it and the filling as one dot. It was two concentric circles,
      // which is the donut's drawing with one ring missing - two categories
      // cannot be told apart by a radius.
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.32),
          const Radius.circular(0.10),
        ),
      );
      path.addArc(
        Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.13),
        0,
        math.pi * 2,
      );
      // A band of nori across the middle of the roll, so the square is a roll
      // and not a box with a dot in it.
      path
        ..moveTo(0.19, 0.42)
        ..lineTo(0.81, 0.42)
        ..moveTo(0.19, 0.58)
        ..lineTo(0.81, 0.58);
    case 'salads':
      // The same bowl as 'salad', under the cuisine's plural id.
      path
        ..moveTo(0.16, 0.58)
        ..quadraticBezierTo(0.50, 0.94, 0.84, 0.58)
        ..lineTo(0.16, 0.58);
      // Leaves, not prongs: three blades that close to a point. Three straight
      // lines rising out of a bowl read as forks.
      for (final dx in <double>[-0.19, 0, 0.19]) {
        path
          ..moveTo(0.5 + dx, 0.56)
          ..quadraticBezierTo(0.5 + dx - 0.11, 0.34, 0.5 + dx * 1.35, 0.14)
          ..quadraticBezierTo(0.5 + dx + 0.11, 0.34, 0.5 + dx, 0.56);
      }
    case 'desserts':
      // A tart in its dish: a wide shallow case, a scalloped crust along the
      // rim, and a cherry in the middle. A cone with a scoop on it read as a
      // map pin at 26 points, which is the one thing a dessert must never be
      // mistaken for.
      path
        ..moveTo(0.16, 0.60)
        ..quadraticBezierTo(0.50, 0.94, 0.84, 0.60)
        ..lineTo(0.16, 0.60);
      for (int i = 0; i < 4; i++) {
        final double x0 = 0.16 + i * 0.17;
        path
          ..moveTo(x0, 0.60)
          ..quadraticBezierTo(x0 + 0.085, 0.44, x0 + 0.17, 0.60);
      }
    case 'cake':
      // A two tier cake with a cherry sitting on the top tier. It used to be
      // one tier with a dome over it and the cherry floating above the dome,
      // and a dome with a knob on it is a serving cloche, not a cake. Two tiers
      // and a cherry that touches the icing cannot be read as a lid.
      path
        ..moveTo(0.18, 0.84)
        ..lineTo(0.82, 0.84)
        ..lineTo(0.82, 0.60)
        ..lineTo(0.18, 0.60)
        ..close()
        ..moveTo(0.30, 0.60)
        ..lineTo(0.70, 0.60)
        ..lineTo(0.70, 0.42)
        ..lineTo(0.30, 0.42)
        ..close()
        ..moveTo(0.18, 0.68)
        ..lineTo(0.82, 0.68)
        ..moveTo(0.30, 0.50)
        ..lineTo(0.70, 0.50);
    case 'donuts':
      // A whole ring with a clear hole, and icing running over the top of it.
      // The ring used to be broken by a bite, which left it as two arcs - the
      // same two arcs the sushi was made of.
      path.addArc(
        Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.34),
        0,
        math.pi * 2,
      );
      path.addArc(
        Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.13),
        0,
        math.pi * 2,
      );
      // A band of nori across the middle of the roll, so the square is a roll
      // and not a box with a dot in it.
      path
        ..moveTo(0.19, 0.42)
        ..lineTo(0.81, 0.42)
        ..moveTo(0.19, 0.58)
        ..lineTo(0.81, 0.58);
      path.moveTo(0.16, 0.50);
      for (int i = 0; i < 4; i++) {
        final double a0 = math.pi + (i / 4) * math.pi;
        final double a1 = math.pi + ((i + 1) / 4) * math.pi;
        final double mid = (a0 + a1) / 2;
        path.quadraticBezierTo(
          0.5 + 0.11 * math.cos(mid),
          0.5 + 0.11 * math.sin(mid),
          0.5 + 0.34 * math.cos(a1),
          0.5 + 0.34 * math.sin(a1),
        );
      }
    case 'salad':
      path
        ..moveTo(0.16, 0.58)
        ..quadraticBezierTo(0.50, 0.94, 0.84, 0.58)
        ..lineTo(0.16, 0.58);
      // Leaves, not prongs: three blades that close to a point. Three straight
      // lines rising out of a bowl read as forks.
      for (final dx in <double>[-0.19, 0, 0.19]) {
        path
          ..moveTo(0.5 + dx, 0.56)
          ..quadraticBezierTo(0.5 + dx - 0.11, 0.34, 0.5 + dx * 1.35, 0.14)
          ..quadraticBezierTo(0.5 + dx + 0.11, 0.34, 0.5 + dx, 0.56);
      }
    default:
      _cupPath(path);
  }
  return path;
}

/// The filled marks: the only places a glyph is solid, because the mark itself
/// uses a solid dot and nothing else.
List<Offset> categoryGlyphDots(String id) => switch (id) {
  'cake' => const <Offset>[Offset(0.50, 0.33)],
  'desserts' => const <Offset>[Offset(0.50, 0.42)],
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
