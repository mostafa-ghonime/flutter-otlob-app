import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otlob_app/data/api/catalog_api.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/models/product.dart';

/// The catalogue client, one per app.
final Provider<CatalogApi> catalogApiProvider = Provider<CatalogApi>(
  (ref) {
    final api = CatalogApi();
    ref.onDispose(api.close);
    return api;
  },
);

/// The seven brands, which the app shows as the restaurants.
final FutureProvider<List<ApiBrand>> brandsProvider =
    FutureProvider<List<ApiBrand>>(
      (ref) => ref.watch(catalogApiProvider).brands(),
    );

/// The eight categories, which the app shows as the tabs inside a brand.
final FutureProvider<List<ApiCategory>> categoriesProvider =
    FutureProvider<List<ApiCategory>>(
      (ref) => ref.watch(catalogApiProvider).categories(),
    );

/// One question asked of the catalogue.
///
/// Immutable: a query that could change under a provider's key would make the
/// cache lie about which question its answer belongs to.
///
/// Value equality on purpose: the same question asked twice is the same
/// provider, so moving between two tabs of the same brand does not re-fetch,
/// and asking a different one does.
@immutable
class ProductQuery {
  const ProductQuery({
    this.search,
    this.brandId,
    this.categoryId,
    this.pageIndex = 1,
    this.pageSize = 20,
  });

  final String? search;
  final int? brandId;
  final int? categoryId;
  final int pageIndex;
  final int pageSize;

  ProductQuery copyWith({int? pageIndex}) => ProductQuery(
    search: search,
    brandId: brandId,
    categoryId: categoryId,
    pageIndex: pageIndex ?? this.pageIndex,
    pageSize: pageSize,
  );

  @override
  bool operator ==(Object other) =>
      other is ProductQuery &&
      other.search == search &&
      other.brandId == brandId &&
      other.categoryId == categoryId &&
      other.pageIndex == pageIndex &&
      other.pageSize == pageSize;

  @override
  int get hashCode => Object.hash(search, brandId, categoryId, pageIndex, pageSize);
}

/// One page of products for a question.
// The family's concrete type is not exported by flutter_riverpod, so the
// annotation the linter asks for cannot be written here.
// ignore: specify_nonobvious_property_types
final productPageProvider = FutureProvider.family<ProductPage, ProductQuery>(
      (ref, query) => ref.watch(catalogApiProvider).products(
        pageIndex: query.pageIndex,
        pageSize: query.pageSize,
        search: query.search,
        brandId: query.brandId,
        categoryId: query.categoryId,
      ),
    );

/// Every product one brand sells.
///
/// Walked page by page, because the API caps a page at twenty and a brand can
/// have more: Starbucks alone has seventeen, and a second brand may not.
// ignore: specify_nonobvious_property_types
final brandProductsProvider = FutureProvider.family<List<ApiProduct>, BrandMenuQuery>(
  (ref, query) => ref.watch(catalogApiProvider).allProducts(
    brandId: query.brandId,
    categoryId: query.categoryId,
    sort: query.sort,
  ),
);

/// One brand's menu, as a question the API can answer.
///
/// The category and the sort are the API's own parameters, so a screen asks
/// the shop for the order it wants instead of sorting a page in memory. Only
/// the two sorts the API honours are offered: its name sorts are ignored on
/// the server, and a control that does nothing is worse than no control.
@immutable
class BrandMenuQuery {
  const BrandMenuQuery({required this.brandId, this.categoryId, this.sort});

  final int brandId;
  final int? categoryId;
  final String? sort;

  static const String priceLowToHigh = 'PriceAsc';
  static const String priceHighToLow = 'PriceDesc';

  @override
  bool operator ==(Object other) =>
      other is BrandMenuQuery &&
      other.brandId == brandId &&
      other.categoryId == categoryId &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(brandId, categoryId, sort);
}

/// Every dish the shop has, for the screens that list the whole catalogue.
///
/// One walk of the pages, mapped to the app's own product model, so a screen
/// reads a list and does not have to know about paging.
final FutureProvider<List<Product>> allProductsProvider = FutureProvider<List<Product>>((ref) async {
  final api = ref.watch(catalogApiProvider);
  return CatalogMapping.products(await api.allProducts());
});

/// How many dishes each brand has, from the shop's own count.
///
/// The number beside a brand is a number a person reads, so it is the shop's
/// count and not the length of a list the app happened to fetch.
final FutureProvider<Map<int, int>> brandCountsProvider = FutureProvider<Map<int, int>>((ref) async {
  final api = ref.watch(catalogApiProvider);
  final brands = await api.brands();
  final counts = <int, int>{};
  for (final brand in brands) {
    final page = await api.products(brandId: brand.id, pageSize: 1);
    counts[brand.id] = page.count;
  }
  return counts;
});

/// How many dishes each category holds, asked of the API rather than counted
/// from whatever happened to be in memory. The bento tile prints this number,
/// so it has to be the shop's own count or it is not printed at all.
final FutureProvider<Map<String, int>> categoryCountsProvider =
    FutureProvider<Map<String, int>>((ref) async {
  final api = ref.watch(catalogApiProvider);
  final categories = await api.categories();
  final counts = <String, int>{};
  for (final category in categories) {
    final page = await api.products(categoryId: category.id, pageSize: 1);
    counts['${category.id}'] = page.count;
  }
  return counts;
});

/// A search of the catalogue, as the API answers it.
///
/// The words go to the shop's own `Search` parameter and the order to its
/// `sort`, so what comes back is the shop's answer to the question rather than
/// a filter over a page that happened to be in memory.
@immutable
class ExploreQuery {
  const ExploreQuery({required this.search, this.sort});

  final String search;
  final String? sort;

  @override
  bool operator ==(Object other) =>
      other is ExploreQuery && other.search == search && other.sort == sort;

  @override
  int get hashCode => Object.hash(search, sort);
}

/// The type is the family's, which the analyzer cannot spell without a name
/// for it, so the declaration is left inferred on purpose.
// ignore: specify_nonobvious_property_types
final exploreSearchProvider = FutureProvider.family<List<Product>, ExploreQuery>((ref, query) async {
  final api = ref.watch(catalogApiProvider);
  final found = await api.allProducts(search: query.search, sort: query.sort);
  return CatalogMapping.products(found);
});

/// One product, by its id. Null when the catalogue has nothing at that id.
// ignore: specify_nonobvious_property_types
final productProvider = FutureProvider.family<ApiProduct?, int>(
      (ref, id) => ref.watch(catalogApiProvider).product(id),
    );
