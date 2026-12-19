// The app's own icon hand, drawn rather than taken from Material, so the set
// and the mark are one family. This is the sheet that gets approved before any
// of them is wired in.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

void main() {
  setUpAll(() async {
    final poppins = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'));
    await poppins.load();
  });

  testWidgets('icon sheet', (tester) async {
    tester.view.physicalSize = const Size(980, 760) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: const Material(
            color: OtlobColors.paper,
            child: _Sheet(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('/tmp/icon-sheet.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}

class _Sheet extends StatelessWidget {
  const _Sheet();

  static const List<(String, IconKind)> icons = <(String, IconKind)>[
    ('home', IconKind.home),
    ('search', IconKind.search),
    ('filter', IconKind.filter),
    ('cart', IconKind.cart),
    ('bell', IconKind.bell),
    ('heart', IconKind.heart),
    ('share', IconKind.share),
    ('back', IconKind.back),
    ('plus', IconKind.plus),
    ('minus', IconKind.minus),
    ('location', IconKind.location),
    ('clock', IconKind.clock),
    ('star', IconKind.star),
    ('check', IconKind.check),
    ('chevron', IconKind.chevron),
    ('profile', IconKind.profile),
    ('bag', IconKind.bag),
    ('receipt', IconKind.receipt),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const OtlobLogo(size: LogoSize.card, clearSpace: false),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'The app\'s icon hand',
                    style: AppTextStyles.screenTitle.copyWith(fontSize: 26),
                  ),
                  Text(
                    'Drawn in the mark\'s language: one stroke weight, round caps, '
                    'a 2 point radius on every corner, nothing filled except state',
                    style: AppTextStyles.meta.copyWith(color: OtlobColors.inkSoft),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final (String name, IconKind kind) in icons)
                _Cell(name: name, kind: kind),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            'In place, at the size they actually render',
            style: AppTextStyles.meta.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              // a search field, 20 point
              Container(
                width: 210,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: OtlobColors.surface,
                  borderRadius: BorderRadius.circular(OtlobRadius.field),
                ),
                child: Row(
                  children: <Widget>[
                    const OtlobIcon(kind: IconKind.search, size: 20, color: OtlobColors.muted),
                    const SizedBox(width: 10),
                    Text(
                      'Search coffee, cakes',
                      style: AppTextStyles.body.copyWith(color: OtlobColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              // a primary button, 20 point
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: OtlobColors.brand,
                  borderRadius: BorderRadius.circular(OtlobRadius.pill),
                ),
                child: Row(
                  children: <Widget>[
                    const OtlobIcon(kind: IconKind.cart, size: 20, color: OtlobColors.ink),
                    const SizedBox(width: 8),
                    Text(
                      'Add to cart',
                      style: AppTextStyles.meta.copyWith(
                        fontWeight: FontWeight.w700,
                        color: OtlobColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              // a bottom bar, 24 point
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: OtlobColors.ink,
                  borderRadius: BorderRadius.circular(OtlobRadius.card),
                ),
                child: Row(
                  children: <Widget>[
                    for (final IconKind kind in <IconKind>[
                      IconKind.home,
                      IconKind.search,
                      IconKind.receipt,
                      IconKind.profile,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: OtlobIcon(kind: kind, size: 24, color: OtlobColors.cream),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            'The active state, which is the only thing the set ever fills',
            style: AppTextStyles.meta.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              // 24 point bar, home active
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: OtlobColors.ink,
                  borderRadius: BorderRadius.circular(OtlobRadius.card),
                ),
                child: Row(
                  children: <Widget>[
                    _ActiveTab(kind: IconKind.home, active: true),
                    _ActiveTab(kind: IconKind.search, active: false),
                    _ActiveTab(kind: IconKind.receipt, active: false),
                    _ActiveTab(kind: IconKind.profile, active: false),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              // 20 point bar, receipt active
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: OtlobColors.ink,
                  borderRadius: BorderRadius.circular(OtlobRadius.field),
                ),
                child: Row(
                  children: <Widget>[
                    _ActiveTab(kind: IconKind.home, active: false, size: 20),
                    _ActiveTab(kind: IconKind.search, active: false, size: 20),
                    _ActiveTab(kind: IconKind.receipt, active: true, size: 20),
                    _ActiveTab(kind: IconKind.profile, active: false, size: 20),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            'On ink and on coral',
            style: AppTextStyles.meta.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: OtlobColors.ink,
                  borderRadius: BorderRadius.circular(OtlobRadius.card),
                ),
                child: Row(
                  children: <Widget>[
                    for (final IconKind kind in <IconKind>[
                      IconKind.home,
                      IconKind.search,
                      IconKind.cart,
                      IconKind.bell,
                      IconKind.heart,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: OtlobIcon(kind: kind, size: 26, color: OtlobColors.cream),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: OtlobColors.brand,
                  borderRadius: BorderRadius.circular(OtlobRadius.card),
                ),
                child: Row(
                  children: <Widget>[
                    for (final IconKind kind in <IconKind>[
                      IconKind.home,
                      IconKind.search,
                      IconKind.cart,
                      IconKind.bell,
                      IconKind.heart,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: OtlobIcon(kind: kind, size: 26, color: OtlobColors.ink),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A tab: the outline when it is at rest, the filled shape plus the coral dot
/// when it is the screen you are on. Filled is state, never decoration.
class _ActiveTab extends StatelessWidget {
  const _ActiveTab({required this.kind, required this.active, this.size = 24});

  final IconKind kind;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: size * 0.55),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          OtlobIcon(
            kind: kind,
            size: size,
            color: active ? OtlobColors.cream : OtlobColors.cream.withValues(alpha: 0.45),
            filled: active,
          ),
          SizedBox(height: size * 0.18),
          Container(
            width: size * 0.22,
            height: size * 0.22,
            decoration: BoxDecoration(
              color: active ? OtlobColors.brand : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.name, required this.kind});

  final String name;
  final IconKind kind;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: OtlobColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.field),
      ),
      child: Column(
        children: <Widget>[
          OtlobIcon(kind: kind, size: 28),
          const SizedBox(height: 8),
          Text(name, style: AppTextStyles.meta.copyWith(fontSize: 10.5)),
        ],
      ),
    );
  }
}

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
    this.filled = false,
    super.key,
  });

  final IconKind kind;
  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _IconPainter(kind: kind, color: color, filled: filled)),
    );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter({required this.kind, required this.color, this.filled = false});

  final IconKind kind;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.075; // one weight for the whole set
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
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
          ..cubicTo(
            s * 0.30, s * 0.26, s * 0.70, s * 0.26, s * 0.70, s * 0.46,
          )
          ..lineTo(s * 0.70, s * 0.70)
          ..lineTo(s * 0.76, s * 0.70);
        canvas.drawPath(path, paint);
        final clapper = Path()
          ..moveTo(s * 0.44, s * 0.80)
          ..arcToPoint(p(0.56, 0.80), radius: Radius.circular(s * 0.07), clockwise: false);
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
          i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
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
          ..arcToPoint(p(0.62, 0.34), radius: Radius.circular(s * 0.12), clockwise: false);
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
      old.kind != kind || old.color != color || old.filled != filled;
}
