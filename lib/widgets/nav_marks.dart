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
enum NavMarkKind { home, explore, cart, orders, profile }

class NavMark extends StatelessWidget {
  const NavMark({
    required this.kind,
    required this.filled,
    required this.color,
    this.size = 22,
    super.key,
  });

  final NavMarkKind kind;
  final bool filled;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MarkPainter(kind: kind, filled: filled, color: color),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.kind,
    required this.filled,
    required this.color,
  });

  final NavMarkKind kind;
  final bool filled;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double unit = size.shortestSide / 24;
    canvas.save();
    canvas.scale(unit, unit);

    final Paint ink = Paint()
      ..color = color
      ..isAntiAlias = true
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 1.7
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
            ..strokeWidth = 1.7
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
              ..strokeWidth = 1.7,
          );
          canvas.drawPath(
            Path()
              ..moveTo(4.6, 20)
              ..quadraticBezierTo(12, 13, 19.4, 20),
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.7
              ..strokeCap = StrokeCap.round,
          );
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.kind != kind || old.filled != filled || old.color != color;
}
