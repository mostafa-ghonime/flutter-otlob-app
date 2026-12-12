import 'package:flutter/material.dart';

import '../models/restaurant.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency.dart';
import 'product_thumb.dart';
import 'rating_badge.dart';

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (restaurant.promo != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.local_offer_rounded, size: 12, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      restaurant.promo!,
                      style: AppTextStyles.meta.copyWith(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Stack(
                    children: <Widget>[
                      SizedBox(
                        width: 86,
                        height: 86,
                        child: ProductThumb(
                          icon: restaurant.icon,
                          tint: restaurant.tint,
                          imageAsset: restaurant.imageAsset,
                          size: 86,
                          radius: 14,
                        ),
                      ),
                      Positioned(
                        left: 6,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.ink.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            restaurant.deliveryTime,
                            style: AppTextStyles.meta.copyWith(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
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
                                style: AppTextStyles.cardTitle,
                              ),
                            ),
                            RatingBadge(rating: restaurant.rating, compact: true),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${restaurant.tags.join(' · ')} · ${restaurant.reviews} reviews',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.meta.copyWith(fontSize: 11),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            _Info(
                              icon: Icons.delivery_dining_rounded,
                              text: restaurant.deliveryFee == 0
                                  ? 'Free delivery'
                                  : '${formatEgp(restaurant.deliveryFee)} delivery',
                            ),
                            const SizedBox(width: 12),
                            _Info(
                              icon: Icons.place_outlined,
                              text: '${restaurant.distanceKm.toStringAsFixed(1)} km',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: onFavourite,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        isFavourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        size: 18,
                        color: isFavourite ? AppColors.primary : AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: AppColors.muted),
        const SizedBox(width: 4),
        Text(text, style: AppTextStyles.meta.copyWith(fontSize: 11)),
      ],
    );
  }
}
