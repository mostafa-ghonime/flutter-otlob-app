import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/brand/app_photo.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/restaurant.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/shimmer.dart';

/// The browse card, drawn the way the frame draws it: a full bleed photograph
/// carrying the offer badge, the heart and the delivery time, with the kitchen's
/// logo chip overlapping the photograph's bottom edge, then the name with its
/// rating, the cuisine line and the delivery row.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    required this.restaurant,
    required this.onTap,
    this.onFavourite,
    this.isFavourite = false,
    super.key,
  });

  final Restaurant restaurant;
  final VoidCallback onTap;
  final VoidCallback? onFavourite;
  final bool isFavourite;

  static const double _photoHeight = 168;

  /// Only the facts the shop actually sent, in the order the design puts
  /// them: the delivery price first, then the distance.
  List<Widget> get _facts {
    final facts = <Widget>[];
    final fee = restaurant.deliveryFee;
    if (fee != null) {
      facts.add(
        _Info(
          icon: Icons.delivery_dining_rounded,
          text: fee == 0 ? 'Free delivery' : '${formatEgp(fee)} delivery',
          accent: true,
        ),
      );
    }
    final distance = restaurant.distanceKm;
    if (distance != null) {
      facts.add(
        _Info(
          icon: Icons.place_outlined,
          text: '${distance.toStringAsFixed(1)} km away',
        ),
      );
    }
    return facts;
  }

  @override
  Widget build(BuildContext context) {
    // A card that opens a restaurant is a button to a screen reader too: the
    // ring was keyboard-only, so the whole list read as plain text and the
    // heart inside it read as nothing at all.
    return Semantics(
      button: true,
      label: 'Open ${restaurant.name}',
      child: FocusRing(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.xl),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // The frame insets the photograph inside the card, white on all
            // four sides, with its own corners. Row 133.
            Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(OtlobRadius.md),
                child: SizedBox(
                  height: _photoHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      if (restaurant.imageAsset != null)
                        AppPhoto(
                          asset: restaurant.imageAsset!,
                          // The photograph is the card's largest surface, so a
                          // blank one is a white hole in the list. While it
                          // decodes the area is the same lit block the rest of
                          // the app uses, and the picture fades in over it.
                          frameBuilder:
                              (context, child, frame, wasSynchronouslyLoaded) {
                                if (wasSynchronouslyLoaded) {
                                  return child;
                                }
                                final loaded = frame != null;
                                return Stack(
                                  fit: StackFit.expand,
                                  children: <Widget>[
                                    if (!loaded &&
                                        !AppMotion.reduced(context))
                                      const ShimmerBox(
                                        height: _photoHeight,
                                        radius: 14,
                                      ),
                                    AnimatedOpacity(
                                      opacity: loaded ||
                                              AppMotion.reduced(context)
                                          ? 1
                                          : 0,
                                      duration: AppMotion.base,
                                      curve: AppMotion.enter,
                                      child: child,
                                    ),
                                  ],
                                );
                              },
                          errorBuilder: (_, _, _) => const AbsentPhoto(),
                        )
                      else
                        const AbsentPhoto(),
                      if (restaurant.promo != null)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            height: 34,
                            padding: const EdgeInsets.symmetric(horizontal: 13),
                            decoration: BoxDecoration(
                              // The frame gives each offer its own fill: the
                              // percentage offer sits on a deep red #B52603, the
                              // buy-one-get-one offer on the coral.
                              color: restaurant.promo!.contains('%')
                                  ? OtlobColors.brandDeep
                                  : AppColors.primary,
                              borderRadius: BorderRadius.circular(OtlobRadius.sm),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.confirmation_number_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  restaurant.promo!,
                                  style: AppTextStyles.meta.copyWith(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Semantics(
                          button: true,
                          label: isFavourite
                              ? 'Remove ${restaurant.name} from saved'
                              : 'Save ${restaurant.name}',
                          child: FocusRing(
                          onTap: onFavourite,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.94),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFavourite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: isFavourite
                                  ? AppColors.primary
                                  : AppColors.ink,
                            ),
                          ),
                          ),
                        ),
                      ),
                      // The frame keeps the logo disc and the delivery time fully
                      // inside the photograph, 14 from its left edge and 12 from
                      // its bottom. Row 138.
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 42,
                              height: 42,
                              padding: const EdgeInsets.all(3.5),
                              decoration: const BoxDecoration(
                                // The frame draws the disc as a circle with a
                                // white ring round a peach fill, sampled
                                // #FFDAD2 off the crop. Row 138.
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFDAD2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  restaurant.icon,
                                  size: 18,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            // The delivery time is a fact, and a fact the shop
                            // did not send draws no chip at all. A pill with
                            // an icon and no words reads as a load that never
                            // finished.
                            if (restaurant.deliveryTime.isNotEmpty) ...<Widget>[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface.withValues(
                                    alpha: 0.96,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    OtlobRadius.card,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.access_time_rounded,
                                      size: 12,
                                      color: AppColors.primaryStrong,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      restaurant.deliveryTime,
                                      style: AppTextStyles.meta.copyWith(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          restaurant.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                        ),
                      ),
                      if (restaurant.rating != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.line.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(OtlobRadius.sm),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: AppColors.primaryStrong,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              restaurant.rating!.toStringAsFixed(1),
                              style: AppTextStyles.meta.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${formatReviews(restaurant.reviews ?? 0)})',
                              style: AppTextStyles.meta.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // The shop's own words, when the shop sent any. An empty
                  // list draws no line rather than an empty one.
                  if (restaurant.tags.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      restaurant.tags.join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.meta.copyWith(fontSize: 11.5),
                    ),
                  ],
                  // The two facts share one line and one width. Fixed, they
                  // overflowed the card by up to 38 pixels when the delivery
                  // fee and the distance were both long. A fact the shop did
                  // not send is left out with its separator, not shown as a
                  // zero: "Free delivery" is a claim, and so is "0.0 km away".
                  if (_facts.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        for (var i = 0; i < _facts.length; i++) ...<Widget>[
                          if (i > 0) ...<Widget>[
                            const SizedBox(width: 10),
                            Text(
                              '·',
                              style: AppTextStyles.meta.copyWith(fontSize: 11),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Flexible(child: _facts[i]),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text, this.accent = false});

  final IconData icon;
  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ? AppColors.primary : AppColors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        // The text gives way before the card does: a long fee and a long
        // distance on one line were pushing the row past the card edge.
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(fontSize: 11, color: color),
          ),
        ),
      ],
    );
  }
}
