import 'package:material_ui/material_ui.dart';

/// The five destinations, drawn here rather than borrowed.
///
/// Material's glyphs are a good default and a bad signature: every app that
/// uses them looks like every other app that uses them, and their weights and
/// curves belong to Google's type, not to this one. These five are drawn on the
/// same 24 unit grid with the same 1.7 unit stroke and the same round joins, so
/// the bar reads as one hand.
///
/// Each mark has a real filled counterpart rather than the same outline in a
/// different colour: the active destination is a solid object, which is what
/// lets the bar answer a tap without a second colour doing all the work.
enum NavMarkKind {
  home,
  explore,
  cart,
  orders,
  profile,
  bell,
  heart,
  search,
  offline,
}

class NavMark extends StatelessWidget {
  const NavMark({
    required this.kind,
    required this.filled,
    required this.color,
    this.size = 22,
    this.weight = 1.7,
    super.key,
  });

  final NavMarkKind kind;
  final bool filled;
  final Color color;
  final double size;

  /// The line weight in grid units; 1.7 is the bar's own, for a 22 point mark.
  final double weight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MarkPainter(
          kind: kind,
          filled: filled,
          color: color,
          weight: weight,
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.kind,
    required this.filled,
    required this.color,
    required this.weight,
  });

  final NavMarkKind kind;
  final bool filled;
  final Color color;

  /// The line weight in grid units. The bar draws at 1.7 because a bar mark is
  /// 22 points; the same mark on a tile-sized stage needs the heavier weight the
  /// rest of the house drawings use at that size, or it reads as a thin sketch
  /// beside them.
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    final double unit = size.shortestSide / 24;
    canvas.save();
    canvas.scale(unit, unit);

    final Paint ink = Paint()
      ..color = color
      ..isAntiAlias = true
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = weight
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case NavMarkKind.home:
        final Path house = Path()
          ..moveTo(12, 3.6)
          ..lineTo(20.4, 10.6)
          ..lineTo(20.4, 20)
          ..lineTo(3.6, 20)
          ..lineTo(3.6, 10.6)
          ..close();
        if (filled) {
          // The door is cut out of the solid house rather than drawn on it, so
          // the glass behind shows through the opening.
          final Path door = Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                const Rect.fromLTWH(9.7, 13.6, 4.6, 6.4),
                const Radius.circular(1.3),
              ),
            );
          canvas.drawPath(
            Path.combine(PathOperation.difference, house, door),
            ink,
          );
        } else {
          canvas.drawPath(house, ink);
        }
      case NavMarkKind.explore:
        // A compass is a needle, and a needle has to read as a direction at
        // 22 points. An even diamond reads as a slit, so the north half is
        // wide and the south half is narrow: the eye takes the asymmetry as
        // "this way" even when the whole mark is only a few pixels across.
        final Path north = Path()
          ..moveTo(12, 5.6)
          ..lineTo(15.4, 12.1)
          ..lineTo(8.6, 12.1)
          ..close();
        final Path south = Path()
          ..moveTo(12, 18.4)
          ..lineTo(14.0, 12.1)
          ..lineTo(10.0, 12.1)
          ..close();
        if (filled) {
          canvas.drawCircle(const Offset(12, 12), 9, ink);
          canvas.drawPath(north, Paint()..color = Colors.white);
          canvas.drawPath(
            south,
            Paint()..color = Colors.white.withValues(alpha: 0.55),
          );
        } else {
          canvas.drawCircle(const Offset(12, 12), 9, ink);
          canvas.drawPath(north, ink..style = PaintingStyle.fill);
          canvas.drawPath(south, ink..style = PaintingStyle.fill);
        }
      case NavMarkKind.cart:
        final RRect bag = RRect.fromRectAndRadius(
          const Rect.fromLTWH(4.6, 8, 14.8, 12.4),
          const Radius.circular(3.2),
        );
        canvas.drawRRect(bag, ink);
        final Path handle = Path()
          ..moveTo(8.8, 8)
          ..quadraticBezierTo(12, 3.2, 15.2, 8);
        canvas.drawPath(
          handle,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = weight
            ..strokeCap = StrokeCap.round,
        );
      case NavMarkKind.orders:
        final Path sheet = Path()
          ..moveTo(5.4, 3.8)
          ..lineTo(18.6, 3.8)
          ..lineTo(18.6, 20.2)
          ..lineTo(15.5, 18.2)
          ..lineTo(12, 20.2)
          ..lineTo(8.5, 18.2)
          ..lineTo(5.4, 20.2)
          ..close();
        canvas.drawPath(sheet, ink);
        final Paint rule = Paint()
          ..color = filled ? Colors.white : color
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round;
        for (final double y in <double>[8.6, 12.2]) {
          canvas.drawLine(Offset(8.4, y), Offset(15.6, y), rule);
        }
      case NavMarkKind.profile:
        if (filled) {
          canvas.drawCircle(const Offset(12, 8.4), 4, ink);
          final Path shoulders = Path()
            ..moveTo(4.4, 20)
            ..quadraticBezierTo(12, 12.4, 19.6, 20)
            ..close();
          canvas.drawPath(shoulders, ink);
        } else {
          canvas.drawCircle(
            const Offset(12, 8.4),
            4,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = weight,
          );
          canvas.drawPath(
            Path()
              ..moveTo(4.6, 20)
              ..quadraticBezierTo(12, 13, 19.4, 20),
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = weight
              ..strokeCap = StrokeCap.round,
          );
        }
      case NavMarkKind.bell:
        // A bell: a body that swells at the shoulder and a line for the clapper.
        // The notifications page needs a subject of its own, and a bell is the
        // one mark that says "something will arrive here".
        final Path bell = Path()
          ..moveTo(6.2, 16.4)
          ..quadraticBezierTo(7.8, 15.2, 7.8, 11.2)
          ..quadraticBezierTo(7.8, 6.6, 12, 6.6)
          ..quadraticBezierTo(16.2, 6.6, 16.2, 11.2)
          ..quadraticBezierTo(16.2, 15.2, 17.8, 16.4)
          ..close();
        canvas.drawPath(bell, ink);
        canvas.drawLine(
          const Offset(10.6, 18.9),
          const Offset(13.4, 18.9),
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = weight
            ..strokeCap = StrokeCap.round,
        );
      case NavMarkKind.heart:
        // A heart with shoulders wide enough to read at 22 points: a narrow
        // one closes into a diamond, and the point at the bottom has to be the
        // only sharp corner on the mark.
        final Path heart = Path()
          ..moveTo(12, 19.6)
          ..cubicTo(4.4, 14.4, 3.6, 10.2, 5.6, 7.6)
          ..cubicTo(7.4, 5.2, 10.6, 5.4, 12, 8.0)
          ..cubicTo(13.4, 5.4, 16.6, 5.2, 18.4, 7.6)
          ..cubicTo(20.4, 10.2, 19.6, 14.4, 12, 19.6)
          ..close();
        canvas.drawPath(heart, ink);
      case NavMarkKind.offline:
        // A cloud with a line struck through it: the page asked for something
        // and the answer never came. The slash is what makes it a failure
        // rather than weather, so it crosses the whole mark and runs past the
        // cloud on both sides.
        final Path cloud = Path()
          ..moveTo(7.0, 17.6)
          ..quadraticBezierTo(3.4, 17.6, 3.4, 14.2)
          ..quadraticBezierTo(3.4, 11.3, 6.2, 10.8)
          ..quadraticBezierTo(7.0, 6.8, 11.2, 6.8)
          ..quadraticBezierTo(14.7, 6.8, 16.0, 9.4)
          ..quadraticBezierTo(19.8, 9.4, 19.8, 13.2)
          ..quadraticBezierTo(19.8, 17.6, 16.4, 17.6)
          ..close();
        canvas.drawPath(cloud, ink);
        canvas.drawLine(
          const Offset(5.0, 4.6),
          const Offset(19.0, 19.4),
          Paint()
            ..color = filled ? Colors.white : color
            ..style = PaintingStyle.stroke
            ..strokeWidth = weight
            ..strokeCap = StrokeCap.round,
        );
      case NavMarkKind.search:
        // A magnifier: the glass is the mark, the handle is what makes it a
        // search rather than a circle with a tick beside it.
        canvas.drawCircle(const Offset(10.6, 10.6), 6.4, ink);
        canvas.drawLine(
          const Offset(15.4, 15.4),
          const Offset(20.0, 20.0),
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = weight
            ..strokeCap = StrokeCap.round,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.kind != kind ||
      old.filled != filled ||
      old.color != color ||
      old.weight != weight;
}
