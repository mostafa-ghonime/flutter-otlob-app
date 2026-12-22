import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/scene/scene_material.dart';

/// Orders when there are none: a ticket on a rail, and a dish behind it.
///
/// The cart's empty screen sets two photographs down side by side. This is the
/// other half of the same idea, not the same layout again: a kitchen ticket
/// hangs at an angle from the top of the screen - the thing an order becomes -
/// and the dish the reader has not ordered yet sits behind it, lower and
/// further back, so the two read as before and after rather than as a pair.
/// The words sit on the ticket itself, which is what a ticket is for, so the
/// screen has no glass pane: reusing the cart's would have made the two
/// screens one screen.
class OrdersEmptyScene extends StatefulWidget {
  const OrdersEmptyScene({required this.onBrowse, super.key});

  final VoidCallback onBrowse;

  @override
  State<OrdersEmptyScene> createState() => _OrdersEmptySceneState();
}

class _OrdersEmptySceneState extends State<OrdersEmptyScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.page + AppMotion.base,
  );

  static const AssetImage _dish =
      AssetImage('assets/imagery/products/treated/smash-burger.jpg');
  static const AssetImage _secondDish =
      AssetImage('assets/imagery/products/treated/iced-caramel-latte.jpg');

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    unawaited(precacheImage(_dish, context));
    unawaited(precacheImage(_secondDish, context));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (AppMotion.reduced(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _slice(double start, double end) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: AppMotion.enter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> first = _slice(0, 0.58);
    final Animation<double> second = _slice(0.10, 0.68);
    final Animation<double> ticket = _slice(0.16, 0.82);
    final Animation<double> button = _slice(0.52, 1);

    return ClipRect(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[AppColors.surfaceAlt, Color(0xFFF3EADF)],
          ),
        ),
        // A page that grows with the reader's text scale scrolls instead of
        // overflowing: the ticket and the two cards are a composition, not a
        // fixed frame, and at 2x the composition is taller than the phone.
        child: SingleChildScrollView(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Transform.rotate(
                angle: -0.032,
                child: SceneArrival(
                  progress: ticket,
                  from: -22,
                  child: _Ticket(
                    onBrowse: widget.onBrowse,
                    buttonProgress: button,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // The dishes they have not ordered yet, set down below the ticket
            // the way the cart sets its two down, so the two screens are the
            // same material in different arrangements.
            SizedBox(
              height: 312,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    left: 16,
                    bottom: 0,
                    child: ScenePhotoCard(
                      image: _dish,
                      size: const Size(182, 248),
                      radius: 26,
                      progress: first,
                      angle: 0.18,
                      restAngle: 0.09,
                      offset: Offset.zero,
                    ),
                  ),
                  Positioned(
                    right: -18,
                    bottom: 34,
                    child: ScenePhotoCard(
                      image: _secondDish,
                      size: const Size(136, 182),
                      radius: 22,
                      progress: second,
                      angle: -0.12,
                      restAngle: -0.06,
                      offset: Offset.zero,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          ),
        ),
      ),
    );
  }
}

/// The kitchen ticket: a strip of paper, torn at the bottom, with the order
/// that has not been placed printed on it.
class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.onBrowse,
    required this.buttonProgress,
  });

  final VoidCallback onBrowse;
  final Animation<double> buttonProgress;

  @override
  Widget build(BuildContext context) {
    return PhysicalShape(
      clipper: const _TicketShape(),
      color: AppColors.surface,
      elevation: 10,
      shadowColor: AppColors.ink.withValues(alpha: 0.28),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Color.lerp(AppColors.surface, AppColors.primary, 0.16),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const NavMark(
                  kind: NavMarkKind.orders,
                  filled: false,
                  color: AppColors.ink,
                  size: 44 * kMarkShare,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'NO ORDERS YET',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // The perforation a ticket is torn along.
          const _Perforation(),
          const SizedBox(height: 16),
          Text(
            'Your orders will live here',
            style: AppTextStyles.cardTitle.copyWith(fontSize: 22, height: 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            'Place one and it waits here, with its status as the kitchen moves '
            'on it.',
            style: AppTextStyles.body.copyWith(
              color: AppColors.muted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          SceneArrival(
            progress: buttonProgress,
            from: 20,
            child: PrimaryButton(
              label: 'Browse the menu',
              onPressed: onBrowse,
            ),
          ),
          ],
        ),
      ),
    );
  }
}

/// The paper of a kitchen ticket: torn along the bottom, and notched on both
/// sides where it was clipped onto the rail.
///
/// A rounded card with a dotted line drawn on it is a card with a drawing on
/// it. The notches are cut into the paper and the bottom edge is torn, so the
/// shadow falls on a ragged edge and the surface reads as paper before a word
/// of it is read.
class _TicketShape extends CustomClipper<Path> {
  const _TicketShape();

  @override
  Path getClip(Size size) {
    const double corner = 16;
    const double notch = 9;
    final double notchY = size.height * 0.30;
    final double base = size.height - 10;

    final Path path = Path()
      ..moveTo(corner, 0)
      ..lineTo(size.width - corner, 0)
      ..quadraticBezierTo(size.width, 0, size.width, corner)
      ..lineTo(size.width, notchY - notch)
      ..arcToPoint(
        Offset(size.width, notchY + notch),
        radius: const Radius.circular(notch),
        clockwise: false,
      )
      ..lineTo(size.width, base);

    // The torn edge, right to left: teeth of uneven depth, because a tear is
    // not a zigzag drawn with a ruler.
    const int teeth = 13;
    final double step = size.width / teeth;
    for (var i = 0; i < teeth; i++) {
      final double x = size.width - step * (i + 1);
      final double depth = i.isEven ? 5 : 11;
      path
        ..lineTo(x + step * 0.5, base - depth)
        ..lineTo(x, base - (i.isEven ? 1 : 3));
    }

    path
      ..lineTo(0, notchY + notch)
      ..arcToPoint(
        Offset(0, notchY - notch),
        radius: const Radius.circular(notch),
        clockwise: false,
      )
      ..lineTo(0, corner)
      ..quadraticBezierTo(0, 0, corner, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// The line a ticket is torn along: holes punched through the paper, evenly
/// spaced from one edge to the other.
///
/// They were laid out with `spaceBetween` over a count derived from the width,
/// which left the last holes squeezed against the edge and read as the line
/// running out of ink. The paper is divided into equal cells instead, so every
/// hole is the same size and the same distance from its neighbour.
class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int count = (constraints.maxWidth / 13).floor().clamp(4, 60);
        return Row(
          children: <Widget>[
            for (var i = 0; i < count; i++)
              SizedBox(
                width: constraints.maxWidth / count,
                child: Center(
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      // Punched out of the paper: the page's tone shows through.
                      color: Color(0xFFEFE7DC),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
