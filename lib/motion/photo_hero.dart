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
    super.key,
  });

  final Object tag;
  final Widget child;

  /// The radius the surface has where it starts.
  final double radius;

  /// The radius it has where it lands.
  final double landRadius;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder:
          (
            BuildContext flightContext,
            Animation<double> animation,
            HeroFlightDirection direction,
            BuildContext fromHeroContext,
            BuildContext toHeroContext,
          ) {
            // On the way back the same animation runs from the header to the
            // card, so the radius travels the other way with it.
            final Animation<double> t = direction == HeroFlightDirection.push
                ? animation
                : ReverseAnimation(animation);
            final Hero source =
                (direction == HeroFlightDirection.push
                        ? fromHeroContext.widget
                        : toHeroContext.widget)
                    as Hero;
            return AnimatedBuilder(
              animation: t,
              builder: (BuildContext context, Widget? child) => ClipRRect(
                borderRadius: BorderRadius.circular(
                  radius + (landRadius - radius) * t.value,
                ),
                child: child,
              ),
              child: source.child,
            );
          },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }
}
