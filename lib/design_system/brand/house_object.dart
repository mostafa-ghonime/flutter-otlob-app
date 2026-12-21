import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';

/// The app's own objects.
///
/// Every tile in the app shows a thing rather than a symbol: a cup, a glass, a
/// bowl, a slice. Those things used to come from a stock emoji set, and the set
/// brought its own palette, its own light and its own proportions, so it sat on
/// the tile instead of belonging to it.
///
/// These are drawn instead, in one painter, to one set of rules:
///
/// * one camera - everything is seen slightly from above, so a rim ellipse is
///   visible on every round form and every object stands on the same ground
///   line;
/// * one key light, from the top left, and one rim light on the upper right
///   that matches the rim the cards and the glass capsule carry;
/// * one ground shadow, an ellipse under the object, blurred, in ink at low
///   alpha, plus a tighter contact shadow where the object meets the tile so it
///   has weight rather than floating;
/// * one scale rule: the object's silhouette fits inside the same 62 units of
///   the 100 unit box, so no object reads bigger than its neighbour;
/// * the palette is the app's - coral, cream, navy, warm neutrals - and a real
///   drink keeps its own colour, with the material, the light and the shadow
///   doing the belonging.
///
/// Adding a category is one entry in [_objects]; there is no asset to export,
/// no licence to record and nothing to decode at runtime.
class HouseObject extends StatelessWidget {
  const HouseObject({required this.id, required this.size, super.key});

  final String id;
  final double size;

  /// Every object fits inside this share of its box, which is what keeps a
  /// small glass and a tall cake looking like siblings.
  static const double share = 0.62;

  /// Whether the house set has an object for this id. A category the set does
  /// not know keeps its drawn glyph rather than borrowing the wrong object.
  static bool has(String id) => _palette.containsKey(id);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ObjectPainter(id)),
    );
  }
}

/// The tone an object is built from: a base colour and the two steps the light
/// and the shadow need.
class _Tone {
  const _Tone(this.base);

  final Color base;

  Color get lit => Color.lerp(base, Colors.white, 0.26)!;
  Color get shade => Color.lerp(base, OtlobColors.ink, 0.22)!;
  Color get deep => Color.lerp(base, OtlobColors.ink, 0.42)!;
}

/// The material a drink or a dish is made of, kept true where the thing has a
/// colour of its own.
const Map<String, Color> _palette = <String, Color>{
  'frappuccino': Color(0xFFD9A16A),
  'latte': Color(0xFFC98B58),
  'mocha': Color(0xFF7B4B33),
  'macchiato': Color(0xFFA9683F),
  'matcha': Color(0xFF7FAE6B),
  'cake': Color(0xFFF2C7C0),
  'donuts': Color(0xFFE9A08C),
  'salad': Color(0xFF6FA55F),
  'salads': Color(0xFF6FA55F),
  'burgers': Color(0xFFC98A4B),
  'pizza': Color(0xFFE0A24C),
  'sushi': Color(0xFFF3EDE3),
  'desserts': Color(0xFFF0C6B4),
  'starbucks': Color(0xFF1E6B4F),
  'costa': Color(0xFFB04A63),
  'cilantro': Color(0xFFD9A257),
  'default': Color(0xFFC9B7A2),
};

class _ObjectPainter extends CustomPainter {
  const _ObjectPainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final double unit = size.shortestSide / 100;
    canvas.save();
    canvas.scale(unit, unit);
    final Color base = _palette[id] ?? _palette['default']!;
    final _Tone tone = _Tone(base);

    _ground(canvas, tone);
    switch (id) {
      case 'frappuccino':
        _frappuccino(canvas, tone);
      case 'latte':
        _mug(canvas, tone, cream: true, handle: true);
      case 'mocha':
        _mug(canvas, tone, cream: true, handle: false);
      case 'macchiato':
        _tumbler(canvas, tone);
      case 'matcha':
        _matcha(canvas, tone);
      case 'salad':
      case 'salads':
        _bowl(canvas, tone, leaves: true);
      case 'cake':
        _cake(canvas, tone);
      case 'donuts':
        _donut(canvas, tone);
      case 'burgers':
        _burger(canvas, tone);
      case 'pizza':
        _pizza(canvas, tone);
      case 'sushi':
        _sushi(canvas, tone);
      case 'desserts':
        _scoop(canvas, tone);
      case 'starbucks':
        _brandCup(canvas, tone, band: const Color(0xFF1E6B4F), lid: false);
      case 'costa':
        _brandCup(canvas, tone, band: const Color(0xFFFF6E54), lid: true);
      case 'cilantro':
        _croissant(canvas, tone);
      default:
        _bag(canvas, tone);
    }
    canvas.restore();
  }

  /// The ground the whole family stands on: a soft ellipse, plus a tighter
  /// contact shadow so the object touches the tile instead of hovering over it.
  void _ground(Canvas canvas, _Tone tone) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 85), width: 58, height: 12),
      Paint()
        ..color = OtlobColors.ink.withValues(alpha: 0.13)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 84), width: 34, height: 6),
      Paint()
        ..color = OtlobColors.ink.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
    );
  }

  /// The fill every object uses: lit from the top left, falling away to the
  /// bottom right, so one light reads across the whole set.
  Paint _fill(_Tone tone, Rect box) => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[tone.lit, tone.base, tone.shade],
      stops: const <double>[0, 0.55, 1],
    ).createShader(box);

  /// The rim: a light edge on the upper right of the silhouette, the same edge
  /// the cards and the glass capsule carry.
  void _rim(Canvas canvas, Path path) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xCCFFFFFF), Color(0x00FFFFFF)],
          stops: <double>[0, 0.55],
        ).createShader(path.getBounds()),
    );
  }

  void _stroke(Canvas canvas, Path path, Color color, double width) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  // ---------------------------------------------------------------- drinks

  void _frappuccino(Canvas canvas, _Tone tone) {
    // A tapered cup: wide at the top, narrow at the foot, with a dome lid.
    final Path cup = Path()
      ..moveTo(34, 44)
      ..lineTo(66, 44)
      ..lineTo(61, 82)
      ..quadraticBezierTo(60.5, 84, 58, 84)
      ..lineTo(42, 84)
      ..quadraticBezierTo(39.5, 84, 39, 82)
      ..close();
    canvas.drawPath(cup, _fill(tone, cup.getBounds()));
    _rim(canvas, cup);

    // The drink's own body, seen through the cup.
    final Path body = Path()
      ..moveTo(36, 52)
      ..lineTo(64, 52)
      ..lineTo(60, 81)
      ..lineTo(40, 81)
      ..close();
    canvas.drawPath(body, Paint()..color = tone.shade.withValues(alpha: 0.55));

    // The lid: a cream dome with a rim, then the straw.
    final Path lid = Path()
      ..moveTo(33, 44)
      ..lineTo(67, 44)
      ..lineTo(65, 37)
      ..quadraticBezierTo(50, 30, 35, 37)
      ..close();
    canvas.drawPath(
      lid,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Colors.white, const Color(0xFFF3EDE3)],
        ).createShader(lid.getBounds()),
    );
    _rim(canvas, lid);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(57, 22, 5, 18),
        const Radius.circular(2.4),
      ),
      Paint()..color = OtlobColors.brand,
    );
  }

  void _mug(
    Canvas canvas,
    _Tone tone, {
    required bool cream,
    required bool handle,
  }) {
    final Rect body = const Rect.fromLTWH(34, 44, 32, 38);
    final RRect mug = RRect.fromRectAndCorners(
      body,
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
      bottomLeft: const Radius.circular(9),
      bottomRight: const Radius.circular(9),
    );
    if (handle) {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(68, 60), radius: 9),
        -math.pi / 2,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..color = tone.base,
      );
    }
    canvas.drawRRect(mug, _fill(tone, body));
    _rim(canvas, Path()..addRRect(mug));

    // The surface inside the rim: an ellipse, so the mug is seen from above.
    canvas.drawOval(
      const Rect.fromLTWH(35, 41, 30, 9),
      Paint()..color = tone.deep,
    );
    if (cream) {
      canvas.drawOval(
        const Rect.fromLTWH(38, 42, 24, 6.5),
        Paint()..color = const Color(0xFFFBF3E6),
      );
      canvas.drawOval(
        const Rect.fromLTWH(43, 43.4, 9, 2.6),
        Paint()..color = const Color(0xFFE8D7BE),
      );
    }
  }

  void _tumbler(Canvas canvas, _Tone tone) {
    final Path glass = Path()
      ..moveTo(37, 40)
      ..lineTo(63, 40)
      ..lineTo(60, 82)
      ..quadraticBezierTo(59.6, 84, 57.5, 84)
      ..lineTo(42.5, 84)
      ..quadraticBezierTo(40.4, 84, 40, 82)
      ..close();
    canvas.drawPath(
      glass,
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
    final Path drink = Path()
      ..moveTo(39, 50)
      ..lineTo(61, 50)
      ..lineTo(58.6, 81.5)
      ..lineTo(41.4, 81.5)
      ..close();
    canvas.drawPath(drink, Paint()..color = tone.base);
    // The crema: a lighter band across the top of the drink.
    canvas.drawOval(
      const Rect.fromLTWH(39, 47, 22, 7),
      Paint()..color = tone.lit,
    );
    _rim(canvas, glass);
  }

  /// Matcha is a bowl and a whisk, not a salad bowl in green: the two sat next
  /// to each other and read as the same object.
  void _matcha(Canvas canvas, _Tone tone) {
    _bowl(canvas, tone, leaves: false);
    final Paint bamboo = Paint()
      ..color = const Color(0xFFD9C08A)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (int i = -3; i <= 3; i++) {
      canvas.drawLine(
        Offset(50 + i * 2.4, 30),
        Offset(50 + i * 3.4, 50),
        bamboo,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(45.5, 27, 9, 5),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFC7A96B),
    );
  }

  void _bowl(Canvas canvas, _Tone tone, {required bool leaves}) {
    final Path bowl = Path()
      ..moveTo(28, 52)
      ..quadraticBezierTo(50, 88, 72, 52)
      ..close();
    canvas.drawPath(bowl, _fill(tone, bowl.getBounds()));
    _rim(canvas, bowl);
    canvas.drawOval(
      const Rect.fromLTWH(28, 47, 44, 12),
      Paint()..color = tone.deep,
    );
    if (leaves) {
      for (final Offset at in <Offset>[
        const Offset(41, 50),
        const Offset(50, 47),
        const Offset(59, 50),
      ]) {
        canvas.drawOval(
          Rect.fromCenter(center: at, width: 14, height: 9),
          Paint()..color = Color.lerp(tone.lit, Colors.white, 0.25)!,
        );
      }
    } else {
      canvas.drawOval(
        const Rect.fromLTWH(33, 49, 34, 8),
        Paint()..color = const Color(0xFF9CCB84),
      );
    }
  }

  // ------------------------------------------------------------- dishes

  void _cake(Canvas canvas, _Tone tone) {
    final Path slice = Path()
      ..moveTo(26, 80)
      ..lineTo(74, 80)
      ..lineTo(64, 44)
      ..lineTo(36, 44)
      ..close();
    canvas.drawPath(slice, _fill(tone, slice.getBounds()));
    _rim(canvas, slice);
    // The cream line between the two sponge layers.
    canvas.drawRect(
      const Rect.fromLTWH(31, 62, 38, 7),
      Paint()..color = const Color(0xFFFFF6EC),
    );
    canvas.drawRect(
      const Rect.fromLTWH(29.5, 72, 41, 5),
      Paint()..color = const Color(0xFFFFF6EC),
    );
    canvas.drawOval(
      const Rect.fromLTWH(36, 39, 28, 10),
      Paint()..color = const Color(0xFFFFF6EC),
    );
    canvas.drawCircle(
      const Offset(50, 39),
      4,
      Paint()..color = OtlobColors.brand,
    );
  }

  void _donut(Canvas canvas, _Tone tone) {
    final Rect ring = const Rect.fromLTWH(30, 44, 40, 40);
    canvas.drawOval(ring, _fill(tone, ring));
    canvas.drawOval(
      Rect.fromCenter(center: ring.center, width: 30, height: 30),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[const Color(0xFFFFF3E6), tone.lit],
        ).createShader(ring),
    );
    canvas.drawOval(
      Rect.fromCenter(center: ring.center, width: 13, height: 13),
      Paint()..color = OtlobColors.paper,
    );
    _rim(canvas, Path()..addOval(ring));
  }

  void _burger(Canvas canvas, _Tone tone) {
    final Path top = Path()
      ..moveTo(28, 56)
      ..quadraticBezierTo(50, 30, 72, 56)
      ..close();
    canvas.drawPath(top, _fill(tone, top.getBounds()));
    _rim(canvas, top);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 57, 44, 7),
        const Radius.circular(3.5),
      ),
      Paint()..color = const Color(0xFF6FA55F),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(29, 64, 42, 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF7B4B33),
    );
    final Path bottom = Path()
      ..moveTo(29, 73)
      ..lineTo(71, 73)
      ..quadraticBezierTo(71, 82, 60, 82)
      ..lineTo(40, 82)
      ..quadraticBezierTo(29, 82, 29, 73)
      ..close();
    canvas.drawPath(bottom, _fill(tone, bottom.getBounds()));
  }

  void _pizza(Canvas canvas, _Tone tone) {
    final Path slice = Path()
      ..moveTo(50, 34)
      ..lineTo(74, 76)
      ..quadraticBezierTo(50, 84, 26, 76)
      ..close();
    canvas.drawPath(slice, _fill(tone, slice.getBounds()));
    _rim(canvas, slice);
    _stroke(
      canvas,
      Path()
        ..moveTo(30, 74)
        ..quadraticBezierTo(50, 82, 70, 74),
      const Color(0xFFC98A4B),
      5,
    );
    for (final Offset at in <Offset>[
      const Offset(45, 55),
      const Offset(56, 62),
      const Offset(43, 68),
    ]) {
      canvas.drawCircle(at, 3, Paint()..color = const Color(0xFFC93F22));
    }
  }

  void _sushi(Canvas canvas, _Tone tone) {
    for (final Offset at in <Offset>[
      const Offset(39, 66),
      const Offset(59, 60),
    ]) {
      final Rect roll = Rect.fromCenter(center: at, width: 30, height: 30);
      canvas.drawOval(roll, _fill(tone, roll));
      canvas.drawOval(
        Rect.fromCenter(center: at, width: 22, height: 22),
        Paint()..color = const Color(0xFF2E3B32),
      );
      canvas.drawOval(
        Rect.fromCenter(center: at, width: 12, height: 12),
        Paint()..color = const Color(0xFFF08A72),
      );
      _rim(canvas, Path()..addOval(roll));
    }
  }

  void _scoop(Canvas canvas, _Tone tone) {
    final Path cone = Path()
      ..moveTo(38, 62)
      ..lineTo(62, 62)
      ..lineTo(50, 84)
      ..close();
    canvas.drawPath(cone, Paint()..color = const Color(0xFFD9A257));
    canvas.drawCircle(
      const Offset(50, 48),
      17,
      _fill(tone, const Rect.fromLTWH(33, 31, 34, 34)),
    );
    canvas.drawCircle(
      const Offset(50, 48),
      17,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = Colors.white.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      const Offset(44, 42),
      4.5,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  // -------------------------------------------------------------- brands

  void _brandCup(
    Canvas canvas,
    _Tone tone, {
    required Color band,
    required bool lid,
  }) {
    final Path cup = Path()
      ..moveTo(34, 42)
      ..lineTo(66, 42)
      ..lineTo(61, 82)
      ..lineTo(39, 82)
      ..close();
    canvas.drawPath(cup, _fill(tone, cup.getBounds()));
    _rim(canvas, cup);
    // The brand's own band, not a pastel: the tile is the brand's colour, the
    // cup carries the mark's stripe.
    canvas.save();
    canvas.clipPath(cup);
    canvas.drawRect(const Rect.fromLTWH(30, 54, 44, 9), Paint()..color = band);
    canvas.restore();
    if (lid) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(32, 37, 36, 7),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFF3EDE3),
      );
    } else {
      canvas.drawOval(
        const Rect.fromLTWH(35, 39, 30, 8),
        Paint()..color = tone.deep,
      );
    }
  }

  void _croissant(Canvas canvas, _Tone tone) {
    // A crescent, not a dome: two horns, a fat middle, and the three rolls
    // drawn as arcs over the body.
    final Path body = Path()
      ..moveTo(24, 70)
      ..quadraticBezierTo(30, 48, 50, 46)
      ..quadraticBezierTo(70, 48, 76, 70)
      ..quadraticBezierTo(66, 62, 50, 62)
      ..quadraticBezierTo(34, 62, 24, 70)
      ..close();
    canvas.drawPath(body, _fill(tone, body.getBounds()));
    _rim(canvas, body);
    for (final double x in <double>[34, 50, 66]) {
      _stroke(
        canvas,
        Path()
          ..moveTo(x, 49)
          ..quadraticBezierTo(x + (x < 50 ? -2 : 2), 55, x, 61),
        tone.shade.withValues(alpha: 0.6),
        1.8,
      );
    }
    // The horns, so the ends taper the way a croissant's do.
    for (final Offset at in <Offset>[
      const Offset(27, 66),
      const Offset(73, 66),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: at, width: 10, height: 7),
        Paint()..color = tone.lit,
      );
    }
  }

  void _bag(Canvas canvas, _Tone tone) {
    final Path bag = Path()
      ..moveTo(32, 46)
      ..lineTo(68, 46)
      ..lineTo(71, 82)
      ..lineTo(29, 82)
      ..close();
    canvas.drawPath(bag, _fill(tone, bag.getBounds()));
    _rim(canvas, bag);
    _stroke(
      canvas,
      Path()
        ..moveTo(32, 54)
        ..lineTo(68, 54),
      tone.shade.withValues(alpha: 0.4),
      1.4,
    );
  }

  @override
  bool shouldRepaint(_ObjectPainter oldDelegate) => oldDelegate.id != id;
}
