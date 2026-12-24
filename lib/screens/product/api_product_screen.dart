import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/state/cart_actions.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/catalog_photo.dart';
import 'package:otlob_app/widgets/error_retry.dart';

/// One dish, as the catalogue describes it.
///
/// The catalogue has a name, a description, a price, a picture, a brand and a
/// category. It has no options, no rating and no reviews, so this page shows
/// exactly those six things and nothing else - a page that invented a spice
/// level or a star rating for a dish would be describing a different product.
class ApiProductScreen extends ConsumerWidget {
  const ApiProductScreen({required this.productId, this.preview, super.key});

  final int productId;

  /// The dish the list already had, so the page can paint while the single
  /// fetch is in flight instead of flashing a spinner over a name it knows.
  final ApiProduct? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fetched = ref.watch(productProvider(productId));
    final product = fetched.value ?? preview;
    if (product == null) {
      return Scaffold(
        backgroundColor: AppColors.surfaceAlt,
        appBar: AppBar(backgroundColor: AppColors.surfaceAlt, elevation: 0),
        body: fetched.hasError
            ? ErrorRetry(
                subject: 'This dish',
                message: errorSentence(fetched.error!, subject: 'This dish'),
                onRetry: () => ref.invalidate(productProvider(productId)),
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }

    final mapped = CatalogMapping.product(product);
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.surfaceAlt,
            elevation: 0,
            title: Text(
              product.name,
              style: AppTextStyles.cardTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 1.4,
                  child: ColoredBox(
                    color: AppColors.tints[product.categoryId % AppColors.tints.length],
                    child: CatalogPhoto(url: product.pictureUrl),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        product.brand.toUpperCase(),
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(product.name, style: AppTextStyles.screenTitle),
                      const SizedBox(height: 10),
                      Text(
                        formatEgp(product.price),
                        style: AppTextStyles.price,
                      ),
                      const SizedBox(height: 18),
                      if (product.description.isNotEmpty) ...<Widget>[
                        Text(
                          'ABOUT THIS ITEM',
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(product.description, style: AppTextStyles.body),
                        const SizedBox(height: 20),
                      ],
                      Text(
                        product.category.toUpperCase(),
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () => addProductToCart(context, ref, mapped),
                          child: Text(
                            'Add to cart · ${formatEgp(product.price)}',
                            style: AppTextStyles.cardTitle.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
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
    );
  }
}
