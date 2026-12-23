import 'package:material_ui/material_ui.dart';

/// A photograph that flies between a card and the page it opens.
///
/// A plain [Hero] moves the picture but keeps the card's corner radius for the
/// whole flight, so the surface arrives at a header with square corners and
/// snaps into the page's radius on the last frame. This one carries the radius
/// with it: it leaves as the card's 18 and lands as the header's 28, which is
/// what makes it read as one object being opened rather than a picture being
/// swapped for another.
class PhotoHero extends StatelessWidget {
  const PhotoHero({
    required this.tag,
    required this.child,
    this.radius = 18,
    this.landRadius = 28,
    this.flightChild,
    super.key,
  });

  final Object tag;
  final Widget child;

  /// The radius the surface has where it starts.
  final double radius;

  /// The radius it has where it lands.
  final double landRadius;

  /// What the flight shows, when the card's own child is a fixed-size thumbnail
  /// that would otherwise sit tiny in the middle of a growing header.
  ///
  /// It is the full photograph, drawn to fill whatever rect the flight is at.
  final Widget? flightChild;

  /// Set to true to paint the flight as a flat red block, which makes an
  /// invisible shuttle obvious in a single frame.
  static const bool debugFlight = bool.fromEnvironment('FLIGHT_DEBUG');

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder:
          (
            flightContext,
            animation,
            direction,
            fromHeroContext,
            toHeroContext,
          ) {
            // On the way back the same animation runs from the header to the
            // card, so the radius travels the other way with it.
            final t = direction == HeroFlightDirection.push
                ? animation
                : ReverseAnimation(animation);
            final source =
                (direction == HeroFlightDirection.push
                        ? fromHeroContext.widget
                        : toHeroContext.widget)
                    as Hero;
            final target =
                (direction == HeroFlightDirection.push
                        ? toHeroContext.widget
                        : fromHeroContext.widget)
                    as Hero;
            return AnimatedBuilder(
              animation: t,
              builder: (context, child) => ClipRRect(
                borderRadius: BorderRadius.circular(
                  radius + (landRadius - radius) * t.value,
                ),
                child: child,
              ),
              child: debugFlight
                  ? const ColoredBox(color: Color(0xFFFF0000))
                  : _shuttle(source: source, target: target),
            );
          },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }

  /// What the flight is made of.
  ///
  /// The bottom layer is the picture the card was already showing, scaled to
  /// whatever size the flight is at: it is decoded, so the flight has pixels on
  /// its first frame instead of arriving empty. The sharp photograph from the
  /// header is laid over it and appears the moment its own decode lands, which
  /// is usually before the flight is halfway across.
  Widget _shuttle({required Hero source, required Hero target}) {
    final from = source.child is ClipRRect
        ? ((source.child as ClipRRect).child ?? const SizedBox.shrink())
        : source.child;
    // The source is laid out at the card's own size first: a FittedBox gives
    // its child unbounded constraints, and a card's Stack cannot be laid out
    // with an infinite width.
    final Widget seed = FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(width: 56, height: 56, child: from),
    );
    if (flightChild == null) {
      return seed;
    }
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[seed, flightChild!],
    );
  }
}
