import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';

/// The app's own icon set, drawn in the mark's hand.
///
/// One stroke weight, round caps and joins, every curve a circle arc, so a 16
/// point icon and a 32 point icon are the same drawing at two sizes rather than
/// two drawings. Nothing in the set is ever filled: the active state of a tab
/// is a full-opacity outline plus a coral dot, because a fill only some shapes
/// can carry is a rule with exceptions in it.
/// The set itself. One stroke weight, round caps and joins, every curve a
/// circle arc, so a 28 point icon and a 16 point icon are the same drawing.
enum IconKind {
  home,
  search,
  filter,
  cart,
  bell,
  heart,
  share,
  back,
  plus,
  minus,
  location,
  clock,
  star,
  check,
  chevron,
  profile,
  bag,
  receipt,
}

class OtlobIcon extends StatelessWidget {
  const OtlobIcon({
    required this.kind,
    this.size = 24,
    this.color = OtlobColors.ink,
    this.weight = 1,
    super.key,
  });

  final IconKind kind;
  final double size;
  final Color color;

  /// How much heavier than the set's one stroke the drawing is. The set is
  /// drawn at a single weight; a destination that is current asks for the same
  /// glyph drawn heavier, so the state lives in the icon itself and not only in
  /// the container behind it.
  final double weight;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _IconPainter(kind: kind, color: color, weight: weight),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter({required this.kind, required this.color, this.weight = 1});

  final IconKind kind;
  final Color color;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.075 * weight; // one weight for the whole set
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final r = Radius.circular(stroke);

    switch (kind) {
      case IconKind.home:
        final path = Path()
          ..moveTo(s * 0.18, s * 0.46)
          ..lineTo(s * 0.5, s * 0.18)
          ..lineTo(s * 0.82, s * 0.46)
          ..lineTo(s * 0.82, s * 0.80)
          ..lineTo(s * 0.18, s * 0.80)
          ..close();
        canvas.drawPath(path, paint);
      case IconKind.search:
        canvas.drawCircle(p(0.44, 0.44), s * 0.24, paint);
        canvas.drawLine(p(0.63, 0.63), p(0.82, 0.82), paint);
      case IconKind.filter:
        // A funnel, because three shortening lines is also how a menu is drawn.
        final funnel = Path()
          ..moveTo(s * 0.20, s * 0.26)
          ..lineTo(s * 0.80, s * 0.26)
          ..lineTo(s * 0.58, s * 0.54)
          ..lineTo(s * 0.58, s * 0.80)
          ..lineTo(s * 0.42, s * 0.70)
          ..lineTo(s * 0.42, s * 0.54)
          ..close();
        canvas.drawPath(funnel, paint);
      case IconKind.cart:
        canvas.drawLine(p(0.14, 0.22), p(0.28, 0.22), paint);
        canvas.drawLine(p(0.28, 0.22), p(0.40, 0.62), paint);
        canvas.drawLine(p(0.40, 0.62), p(0.80, 0.62), paint);
        canvas.drawLine(p(0.34, 0.34), p(0.82, 0.34), paint);
        canvas.drawCircle(p(0.44, 0.80), stroke * 0.9, Paint()..color = color);
        canvas.drawCircle(p(0.74, 0.80), stroke * 0.9, Paint()..color = color);
      case IconKind.bell:
        // A dome that starts at the base line and closes across it, with the
        // clapper as its own short arc: the first drawing's dome was too round
        // and read as a bag.
        final path = Path()
          ..moveTo(s * 0.24, s * 0.70)
          ..lineTo(s * 0.30, s * 0.70)
          ..lineTo(s * 0.30, s * 0.46)
          ..cubicTo(s * 0.30, s * 0.26, s * 0.70, s * 0.26, s * 0.70, s * 0.46)
          ..lineTo(s * 0.70, s * 0.70)
          ..lineTo(s * 0.76, s * 0.70);
        canvas.drawPath(path, paint);
        final clapper = Path()
          ..moveTo(s * 0.44, s * 0.80)
          ..arcToPoint(
            p(0.56, 0.80),
            radius: Radius.circular(s * 0.07),
            clockwise: false,
          );
        canvas.drawPath(clapper, paint);
      case IconKind.heart:
        final path = Path()
          ..moveTo(s * 0.5, s * 0.78)
          ..cubicTo(s * 0.16, s * 0.56, s * 0.20, s * 0.24, s * 0.40, s * 0.28)
          ..cubicTo(s * 0.46, s * 0.29, s * 0.50, s * 0.34, s * 0.5, s * 0.38)
          ..cubicTo(s * 0.50, s * 0.34, s * 0.54, s * 0.29, s * 0.60, s * 0.28)
          ..cubicTo(s * 0.80, s * 0.24, s * 0.84, s * 0.56, s * 0.5, s * 0.78);
        canvas.drawPath(path, paint);
      case IconKind.share:
        canvas.drawLine(p(0.5, 0.18), p(0.5, 0.62), paint);
        canvas.drawLine(p(0.34, 0.34), p(0.5, 0.18), paint);
        canvas.drawLine(p(0.66, 0.34), p(0.5, 0.18), paint);
        canvas.drawLine(p(0.24, 0.56), p(0.24, 0.82), paint);
        canvas.drawLine(p(0.24, 0.82), p(0.76, 0.82), paint);
        canvas.drawLine(p(0.76, 0.82), p(0.76, 0.56), paint);
      case IconKind.back:
        canvas.drawLine(p(0.62, 0.22), p(0.34, 0.5), paint);
        canvas.drawLine(p(0.34, 0.5), p(0.62, 0.78), paint);
      case IconKind.plus:
        canvas.drawLine(p(0.5, 0.24), p(0.5, 0.76), paint);
        canvas.drawLine(p(0.24, 0.5), p(0.76, 0.5), paint);
      case IconKind.minus:
        canvas.drawLine(p(0.24, 0.5), p(0.76, 0.5), paint);
      case IconKind.location:
        final path = Path()
          ..moveTo(s * 0.5, s * 0.84)
          ..cubicTo(s * 0.24, s * 0.56, s * 0.26, s * 0.18, s * 0.5, s * 0.18)
          ..cubicTo(s * 0.74, s * 0.18, s * 0.76, s * 0.56, s * 0.5, s * 0.84);
        canvas.drawPath(path, paint);
        canvas.drawCircle(p(0.5, 0.42), s * 0.10, paint);
      case IconKind.clock:
        canvas.drawCircle(p(0.5, 0.5), s * 0.32, paint);
        canvas.drawLine(p(0.5, 0.32), p(0.5, 0.5), paint);
        canvas.drawLine(p(0.5, 0.5), p(0.64, 0.58), paint);
      case IconKind.star:
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final angle = -math.pi / 2 + i * math.pi / 5;
          final radius = i.isEven ? s * 0.32 : s * 0.14;
          final point = Offset(
            s * 0.5 + radius * math.cos(angle),
            s * 0.5 + radius * math.sin(angle),
          );
          i == 0
              ? path.moveTo(point.dx, point.dy)
              : path.lineTo(point.dx, point.dy);
        }
        path.close();
        canvas.drawPath(path, paint);
      case IconKind.check:
        canvas.drawLine(p(0.24, 0.52), p(0.44, 0.72), paint);
        canvas.drawLine(p(0.44, 0.72), p(0.78, 0.30), paint);
      case IconKind.chevron:
        canvas.drawLine(p(0.42, 0.28), p(0.62, 0.5), paint);
        canvas.drawLine(p(0.62, 0.5), p(0.42, 0.72), paint);
      case IconKind.profile:
        canvas.drawCircle(p(0.5, 0.34), s * 0.16, paint);
        // The shoulders rise to meet the head rather than starting low and
        // leaving a gap at 20 points.
        final shoulders = Path()
          ..moveTo(s * 0.22, s * 0.80)
          ..cubicTo(s * 0.24, s * 0.60, s * 0.76, s * 0.60, s * 0.78, s * 0.80);
        canvas.drawPath(shoulders, paint);
      case IconKind.bag:
        final path = RRect.fromRectAndRadius(
          Rect.fromLTRB(s * 0.24, s * 0.34, s * 0.76, s * 0.82),
          r,
        );
        canvas.drawRRect(path, paint);
        final handle = Path()
          ..moveTo(s * 0.38, s * 0.34)
          ..arcToPoint(
            p(0.62, 0.34),
            radius: Radius.circular(s * 0.12),
            clockwise: false,
          );
        canvas.drawPath(handle, paint);
      case IconKind.receipt:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(s * 0.28, s * 0.18, s * 0.72, s * 0.82),
            r,
          ),
          paint,
        );
        canvas.drawLine(p(0.38, 0.38), p(0.62, 0.38), paint);
        canvas.drawLine(p(0.38, 0.52), p(0.62, 0.52), paint);
        canvas.drawLine(p(0.38, 0.66), p(0.52, 0.66), paint);
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.kind != kind || old.color != color || old.weight != weight;
}
