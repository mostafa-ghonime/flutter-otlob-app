import 'package:flutter/material.dart';

import '../models/restaurant.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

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

  @override
  Widget build(BuildContext context) {
    final Color tint =
        AppColors.tints[restaurant.tint % AppColors.tints.length];
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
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
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: _photoHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      if (restaurant.imageAsset != null)
                        Image.asset(
                          restaurant.imageAsset!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _Cover(icon: restaurant.icon, tint: tint),
                        )
                      else
                        _Cover(icon: restaurant.icon, tint: tint),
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
                                  ? const Color(0xFFB52603)
                                  : AppColors.primary,
                              borderRadius: BorderRadius.circular(9),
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
                        child: GestureDetector(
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
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.access_time_rounded,
                                    size: 12,
                                    color: AppColors.primary,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.line.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              restaurant.rating.toStringAsFixed(1),
                              style: AppTextStyles.meta.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${_reviews(restaurant.reviews)})',
                              style: AppTextStyles.meta.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.tags.join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.meta.copyWith(fontSize: 11.5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      _Info(
                        icon: Icons.delivery_dining_rounded,
                        text: restaurant.deliveryFee == 0
                            ? 'Free delivery'
                            : 'EGP ${restaurant.deliveryFee.toStringAsFixed(0)} delivery',
                        accent: true,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '·',
                        style: AppTextStyles.meta.copyWith(fontSize: 11),
                      ),
                      const SizedBox(width: 10),
                      _Info(
                        icon: Icons.place_outlined,
                        text:
                            '${restaurant.distanceKm.toStringAsFixed(1)} km away',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Reviews print the way the frame writes them: 1240 shortens to 1.2k, 500 stays 500+.
  String _reviews(int count) {
    if (count >= 1000) {
      final double k = count / 1000;
      return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
    }
    if (count >= 500) {
      return '$count+';
    }
    return '$count';
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.icon, required this.tint});

  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tint,
      alignment: Alignment.center,
      child: Icon(icon, size: 52, color: AppColors.ink.withValues(alpha: 0.45)),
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
    final Color color = accent ? AppColors.primary : AppColors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.meta.copyWith(fontSize: 11, color: color),
        ),
      ],
    );
  }
}
