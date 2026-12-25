import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/models/restaurant.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/restaurant_card.dart';
import 'package:otlob_app/widgets/scene/favourites_empty_scene.dart';
import 'package:otlob_app/widgets/section_header.dart';

/// What the person saved, in the order they saved it.
///
/// A favourites list that reorders itself is a list you have to search: the
/// newest save goes on top, and the rest keep the order they arrived in.
class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The ids are the device's; the names, prices and photographs are the
    // shop's, looked up when the screen opens. A saved dish the shop no longer
    // sells comes back as nothing and is simply not drawn.
    final content = ref.watch(favouritesContentProvider);
    final restaurants = <Restaurant>[
      for (final restaurant in content.asData?.value.restaurants ?? const <Restaurant>[])
        restaurant,
    ].reversed.toList(growable: false);
    final dishes = <Product>[
      for (final product in content.asData?.value.products ?? const <Product>[])
        product,
    ].reversed.toList(growable: false);
    final empty = restaurants.isEmpty && dishes.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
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
          ? FavouritesEmptyScene(
              onBrowse: () => context.go(AppRoutes.explore),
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
                          // A saved brand opens the shop's own menu for it.
                          onTap: () {
                            final id = int.tryParse(restaurants[i].id);
                            if (id != null) unawaited(context.push(AppRoutes.brandPath(id)));
                          },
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
                              context.go(AppRoutes.productPath(dishes[i].id)),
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
                borderRadius: BorderRadius.circular(OtlobRadius.chip),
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
