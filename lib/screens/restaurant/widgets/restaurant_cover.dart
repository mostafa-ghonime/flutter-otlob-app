import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/restaurant.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/hero_image.dart';

/// The top of a restaurant page that has no photograph of its kitchen.
///
/// A photograph of some other kitchen would be a claim about this one, so the
/// cover is drawn from what the page actually knows: the brand's own tint as
/// the ground, the restaurant's name set large in it, and the facts a reader
/// decides on before scrolling. Nothing here is a placeholder and nothing is
/// borrowed: every word and every number comes off [restaurant].
class RestaurantCover extends StatefulWidget {
  const RestaurantCover({
    required this.restaurant,
    this.height = 236,
    this.isFavourite = false,
    this.onBack,
    this.onFavourite,
    this.onShare,
    super.key,
  });

  final Restaurant restaurant;
  final double height;
  final bool isFavourite;
  final VoidCallback? onBack;
  final VoidCallback? onFavourite;
  final VoidCallback? onShare;

  @override
  State<RestaurantCover> createState() => _RestaurantCoverState();
}

class _RestaurantCoverState extends State<RestaurantCover>
    with SingleTickerProviderStateMixin {
  // One clock for the whole cover, so the three lines arrive in the order the
  // page reads in and the still is never caught waiting on a timer.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed && !_controller.isAnimating) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _beat(double from, double to) => CurvedAnimation(
    parent: _controller,
    curve: Interval(from, to, curve: AppMotion.enter),
  );

  Widget _arrive(Animation<double> beat, double lift, Widget child) {
    return FadeTransition(
      opacity: beat,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, lift / 100),
          end: Offset.zero,
        ).animate(beat),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.restaurant;
    final ground = AppColors.tints[restaurant.tint % AppColors.tints.length];
    final reduced = AppMotion.reduced(context);
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: <Widget>[
          Container(
            width: double.infinity,
            height: widget.height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              // Two stops of the brand's own tint: the ground has depth
              // without borrowing a colour the palette does not have.
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color.lerp(ground, AppColors.surface, 0.55)!,
                  ground,
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
            ),
            child: Stack(
              children: <Widget>[
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _arrive(
                        _beat(0, 0.55),
                        8,
                        Text(
                          restaurant.tags.join('  ·  ').toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.meta.copyWith(
                            fontSize: 10.5,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.1,
                            color: AppColors.ink.withValues(alpha: 0.62),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      _arrive(
                        _beat(0.16, 0.72),
                        14,
                        Text(
                          restaurant.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.display.copyWith(
                            fontSize: 31,
                            height: 1.08,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 11),
                      _arrive(
                        _beat(0.32, 0.9),
                        14,
                        // A wrap, not a row: at twice the text size the
                        // rating, the review count and the delivery time do
                        // not fit on one 280 wide line, and a row would push
                        // the last item 218 pixels past the edge. The pieces
                        // keep their order and their dots and move to a
                        // second line when the text grows.
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          // No spacing of its own: the gaps are the ones the
                          // row had, so the line at normal text size is the
                          // same line to the pixel.
                          runSpacing: 2,
                          children: <Widget>[
                            // Each piece appears only when the shop sent it.
                            // A missing rating is not a 0.0 and a missing fee
                            // is not "Free delivery".
                            if (restaurant.rating != null) ...<Widget>[
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: AppColors.ink,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    restaurant.rating!.toStringAsFixed(1),
                                    style: AppTextStyles.meta.copyWith(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${formatReviews(restaurant.reviews ?? 0)})',
                                style:
                                    AppTextStyles.meta.copyWith(fontSize: 12),
                              ),
                            ],
                            if (restaurant.deliveryTime.isNotEmpty) ...<Widget>[
                              if (restaurant.rating != null) const _Dot(),
                              Text(
                                restaurant.deliveryTime,
                                style:
                                    AppTextStyles.meta.copyWith(fontSize: 12),
                              ),
                            ],
                            if (restaurant.deliveryFee != null) ...<Widget>[
                              const _Dot(),
                              Text(
                                restaurant.deliveryFee == 0
                                    ? 'Free delivery'
                                    : '${formatEgp(restaurant.deliveryFee!)} delivery',
                                style:
                                    AppTextStyles.meta.copyWith(fontSize: 12),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 14,
            left: 16,
            right: 16,
            child: Row(
              children: <Widget>[
                HeroCircleButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onTap: widget.onBack,
                ),
                const Spacer(),
                if (widget.onShare != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: HeroCircleButton(
                      icon: Icons.ios_share_rounded,
                      label: 'Share',
                      onTap: widget.onShare,
                    ),
                  ),
                if (widget.onFavourite != null)
                  HeroCircleButton(
                    icon: widget.isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    label: widget.isFavourite
                        ? 'Remove from favourites'
                        : 'Add to favourites',
                    onTap: widget.onFavourite,
                    color: widget.isFavourite
                        ? AppColors.primary
                        : AppColors.ink,
                  ),
              ],
            ),
          ),
          // The ground itself arrives: the tint washes in under the type
          // instead of the type appearing on a finished page.
          if (!reduced)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => ColoredBox(
                    color: ground.withValues(
                      alpha: (1 - _beat(0, 0.5).value).clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Container(
        width: 3,
        height: 3,
        decoration: BoxDecoration(
          color: AppColors.ink.withValues(alpha: 0.35),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
