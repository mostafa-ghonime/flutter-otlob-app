import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/screens/product/api_product_screen.dart';
import 'package:otlob_app/state/cart_actions.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/card_entrance.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/product_card.dart';

/// One brand's menu: its products, with the categories as the tabs above them.
///
/// The catalogue is the source's, and the source is a brand with products, not
/// a restaurant with a rating, a delivery fee and opening hours. So this page
/// shows what the catalogue actually has - the name, the products, their
/// prices, their pictures - and does not print a rating nobody measured or a
/// delivery time nobody promised.
class BrandMenuScreen extends ConsumerStatefulWidget {
  const BrandMenuScreen({required this.brandId, this.brandName, super.key});

  final int brandId;

  /// The name the previous screen already knew, so the header can say it while
  /// the products are still on their way.
  final String? brandName;

  @override
  ConsumerState<BrandMenuScreen> createState() => _BrandMenuScreenState();
}

class _BrandMenuScreenState extends ConsumerState<BrandMenuScreen> {
  /// Null is "all of them": the first tab.
  int? _categoryId;

  /// Only the two sorts the API honours. Its name sorts are ignored on the
  /// server, and offering them would be offering nothing.
  String? _sort;

  @override
  Widget build(BuildContext context) {
    // Two questions, both the API's: one for the whole brand (so the tabs know
    // which categories exist) and one for the list on screen (category and
    // order asked of the shop rather than filtered here).
    final all = ref.watch(brandProductsProvider(BrandMenuQuery(brandId: widget.brandId)));
    final products = ref.watch(
      brandProductsProvider(
        BrandMenuQuery(brandId: widget.brandId, categoryId: _categoryId, sort: _sort),
      ),
    );
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        bottom: false,
        child: products.when(
          loading: () => _Shell(
            title: widget.brandName ?? 'Menu',
            brandId: widget.brandId,
            child: const Center(child: CircularProgressIndicator()),
          ),
          error: (error, stack) => _Shell(
            title: widget.brandName ?? 'Menu',
            brandId: widget.brandId,
            child: ErrorRetry(
              subject: 'This menu',
              message: errorSentence(error, subject: 'This menu'),
              onRetry: () => ref.invalidate(brandProductsProvider),
            ),
          ),
          data: (apiProducts) => _Body(
            brandId: widget.brandId,
            brandName: widget.brandName,
            apiProducts: apiProducts,
            categories: all.asData?.value ?? apiProducts,
            categoryId: _categoryId,
            sort: _sort,
            onSort: (value) => setState(() => _sort = value),
            onCategory: (id) => setState(() => _categoryId = id),
          ),
        ),
      ),
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.title, required this.child, this.brandId});

  final String title;
  final Widget child;
  final int? brandId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _Header(title: title, brandId: brandId),
        Expanded(child: child),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.brandId});

  final String title;

  /// The brand this page is about, when it is known: the heart saves the
  /// shop's own id on the device, the same way the dish page does.
  final int? brandId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 20, 8),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
            ),
          ),
          if (brandId != null) _BrandHeart(brandId: brandId!),
        ],
      ),
    );
  }
}

/// The heart on a shop brand: the shop's own id, saved on the device.
class _BrandHeart extends ConsumerWidget {
  const _BrandHeart({required this.brandId});

  final int brandId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(favouritesProvider).isFavouriteRestaurant('$brandId');
    return Semantics(
      button: true,
      label: saved ? 'Remove this shop from saved' : 'Save this shop',
      child: IconButton(
        onPressed: () =>
            ref.read(favouritesProvider.notifier).toggleRestaurant('$brandId'),
        icon: Icon(
          saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: saved ? AppColors.primary : AppColors.ink,
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.brandId,
    required this.brandName,
    required this.apiProducts,
    required this.categories,
    required this.categoryId,
    required this.sort,
    required this.onSort,
    required this.onCategory,
  });

  final int brandId;
  final String? brandName;
  final List<ApiProduct> apiProducts;
  /// The whole brand, so the tabs know which categories exist even when the
  /// list on screen is one of them.
  final List<ApiProduct> categories;
  final int? categoryId;
  final String? sort;
  final ValueChanged<String?> onSort;
  final ValueChanged<int?> onCategory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = brandName ??
        (apiProducts.isEmpty ? 'Menu' : apiProducts.first.brand);
    if (apiProducts.isEmpty) {
      return _Shell(
        title: title,
        brandId: brandId,
        child: const EmptyState(
          eyebrow: 'Menu',
          title: 'Nothing on this menu yet',
          message: 'This brand has no dishes in the catalogue right now.',
        ),
      );
    }

    // The tabs are the categories this brand actually has, in the catalogue's
    // own order, with "All" in front of them.
    final present = <int, String>{};
    for (final product in categories) {
      present.putIfAbsent(product.categoryId, () => product.category);
    }
    final order = <int>[
      for (final category in _categoryOrder(categories)) category,
    ];
    final tabs = <String>['All', for (final id in order) present[id]!];
    final selected = categoryId == null ? 0 : order.indexOf(categoryId!) + 1;

    // The API answered with the category and the order that were asked for;
    // filtering again here would be filtering the answer, not the catalogue.
    final shown = apiProducts;

    final products = CatalogMapping.products(shown);

    return Column(
      children: <Widget>[
        _Header(title: title, brandId: brandId),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 26 + AppBottomNav.clearance),
            children: <Widget>[
              _CategoryTabs(
                labels: tabs,
                selectedIndex: selected.clamp(0, tabs.length - 1),
                onSelected: (index) => onCategory(index == 0 ? null : order[index - 1]),
              ),
              const SizedBox(height: 10),
              // Two orders, both of which the shop actually applies. A menu of
              // seventy-four dishes with no way to sort it by price is worse
              // than one with two orders and no false ones.
              Align(
                alignment: Alignment.centerRight,
                child: PopupMenuButton<String?>(
                  initialValue: sort,
                  tooltip: 'Sort the menu',
                  onSelected: onSort,
                  itemBuilder: (context) => const <PopupMenuEntry<String?>>[
                    PopupMenuItem<String?>(child: Text('Menu order')),
                    PopupMenuItem<String?>(
                      value: BrandMenuQuery.priceLowToHigh,
                      child: Text('Price: low to high'),
                    ),
                    PopupMenuItem<String?>(
                      value: BrandMenuQuery.priceHighToLow,
                      child: Text('Price: high to low'),
                    ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Text('Sort', style: AppTextStyles.meta.copyWith(color: AppColors.muted)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // The app's own card, not a row of text: the same photograph,
              // tint, press state and entrance the rest of the app draws. The
              // API supplies what is under it, nothing about how it looks.
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: products.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: ProductCard.columnsFor(context),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: ProductCard.heightFor(
                    context,
                    base: ProductCard.widthFor(context) * 1.284,
                  ),
                ),
                itemBuilder: (context, index) {
                  final product = products[index];
                  final source = shown[index];
                  return CardEntrance(
                    index: index,
                    child: ProductCard(
                      product: product,
                      // The id is the shop's; the list is the device's.
                      isFavourite: ref
                          .watch(favouritesProvider)
                          .isFavouriteProduct('${source.id}'),
                      onFavourite: () => ref
                          .read(favouritesProvider)
                          .toggleProduct('${source.id}'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ApiProductScreen(
                            productId: source.id,
                            preview: source,
                          ),
                        ),
                      ),
                      onAdd: () => addProductToCart(context, ref, product),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The catalogue's category order, taken from the products themselves so the
  /// tabs do not need a second request.
  List<int> _categoryOrder(List<ApiProduct> products) {
    final seen = <int>[];
    for (final product in products) {
      if (!seen.contains(product.categoryId)) {
        seen.add(product.categoryId);
      }
    }
    return seen;
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.line,
                ),
              ),
              child: Text(
                labels[index],
                style: AppTextStyles.meta.copyWith(
                  color: isSelected ? AppColors.onPrimary : AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
