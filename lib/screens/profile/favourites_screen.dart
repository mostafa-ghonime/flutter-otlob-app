import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/models/restaurant.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/restaurant_card.dart';
import 'package:otlob_app/widgets/section_header.dart';

/// What the person saved, in the order they saved it.
///
/// A favourites list that reorders itself is a list you have to search: the
/// newest save goes on top, and the rest keep the order they arrived in.
class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favourites = ref.watch(favouritesProvider);
    final restaurants = <Restaurant>[
      for (final id in favourites.restaurants.toList().reversed)
        ?Catalog.maybeRestaurantById(id),
    ];
    final dishes = <Product>[
      for (final id in favourites.products.toList().reversed)
        ?Catalog.maybeProductById(id),
    ];
    final empty = restaurants.isEmpty && dishes.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        actions: const <Widget>[OtlobMarkAction()],
        title: const Text('Favourites'),
        leading: FocusHalo(
          shape: BoxShape.circle,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            onPressed: () => context.popIfPossible(),
          ),
        ),
      ),
      body: empty
          ? EmptyState(
              eyebrow: 'Favourites',
              mark: NavMarkKind.heart,
              tint: AppColors.primaryTint,
              title: 'Nothing saved yet',
              message:
                  'Tap the heart on a restaurant or a dish and it waits for '
                  'you here.',
              actionLabel: 'Find something',
              onAction: () => context.go(AppRoutes.explore),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
              children: <Widget>[
                if (restaurants.isNotEmpty) ...<Widget>[
                  const SectionHeader(title: 'Restaurants', eyebrow: true),
                  const SizedBox(height: 12),
                  for (var i = 0; i < restaurants.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FadeSlideIn(
                        delay: AppMotion.staggerAt(i),
                        child: RestaurantCard(
                          restaurant: restaurants[i],
                          isFavourite: true,
                          onFavourite: () => ref
                              .read(favouritesProvider)
                              .toggleRestaurant(restaurants[i].id),
                          onTap: () => context.push(
                            AppRoutes.restaurantPath(restaurants[i].id),
                          ),
                        ),
                      ),
                    ),
                ],
                if (dishes.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  const SectionHeader(title: 'Dishes', eyebrow: true),
                  const SizedBox(height: 12),
                  for (var i = 0; i < dishes.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FadeSlideIn(
                        delay: AppMotion.staggerAt(i),
                        child: _DishRow(
                          product: dishes[i],
                          onTap: () =>
                              context.push(AppRoutes.productPath(dishes[i].id)),
                          onRemove: () => ref
                              .read(favouritesProvider)
                              .toggleProduct(dishes[i].id),
                        ),
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.product,
    required this.onTap,
    required this.onRemove,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return FocusRing(
      onTap: onTap,
      radius: OtlobRadius.lg,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.lg),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(product.icon, size: 24, color: AppColors.inkSoft),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 2),
                  Text(product.brand, style: AppTextStyles.meta),
                ],
              ),
            ),
            FocusHalo(
              shape: BoxShape.circle,
              child: IconButton(
                onPressed: onRemove,
                tooltip: 'Remove from favourites',
                icon: const Icon(
                  Icons.favorite_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
