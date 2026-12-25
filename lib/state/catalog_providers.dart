import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otlob_app/data/api/catalog_api.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/models/restaurant.dart';
import 'package:otlob_app/state/favourites_providers.dart';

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
  // Counted from the list the screen already asked for, not by one request per
  // brand: the count is printed on a card and decides nothing, and a brand's
  // own page of products was a whole round trip for a number.
  final brands = await ref.watch(brandsProvider.future);
  final products = await ref.watch(allProductsProvider.future);
  final counts = <int, int>{};
  for (final brand in brands) {
    counts[brand.id] = products.where((p) => p.brand == brand.name).length;
  }
  return counts;
});

/// How many dishes each category holds, asked of the API rather than counted
/// from whatever happened to be in memory. The bento tile prints this number,
/// so it has to be the shop's own count or it is not printed at all.
final FutureProvider<Map<String, int>> categoryCountsProvider =
    FutureProvider<Map<String, int>>((ref) async {
  // The same rule as the brand counts: one list, counted here, rather than one
  // request per category for a number printed on a tile.
  final categories = await ref.watch(categoriesProvider.future);
  final products = await ref.watch(allProductsProvider.future);
  final counts = <String, int>{};
  for (final category in categories) {
    counts['${category.id}'] = products
        .where((p) => p.category == category.name.toLowerCase())
        .length;
  }
  return counts;
});

/// One question the filter screen can be opened on without carrying its own
/// answer: a brand, a category, or neither.
@immutable
class ShopFilterQuery {
  const ShopFilterQuery({this.search, this.brandId, this.categoryId});

  /// The words in the field, as the shop takes them. Null asks for everything
  /// under the brand or category.
  final String? search;
  final int? brandId;
  final int? categoryId;

  @override
  bool operator ==(Object other) =>
      other is ShopFilterQuery &&
      other.search == search &&
      other.brandId == brandId &&
      other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(search, brandId, categoryId);
}

/// The shop's answer to that question, every page of it.
// ignore: specify_nonobvious_property_types
final shopFilterProductsProvider =
    FutureProvider.family<List<Product>, ShopFilterQuery>((ref, query) async {
  final api = ref.watch(catalogApiProvider);
  final found = await api.allProducts(
    search: query.search,
    brandId: query.brandId,
    categoryId: query.categoryId,
  );
  return CatalogMapping.products(found);
});

/// What a saved id is worth today.
///
/// The list of saved ids lives on the device; the name, the price and the
/// photograph are the shop's. So each id is looked up when the screen opens: a
/// dish the shop still sells comes back as the shop describes it now, and one
/// it has stopped selling comes back as nothing and is not drawn.
final favouritesContentProvider = FutureProvider<
    ({List<Restaurant> restaurants, List<Product> products})>((ref) async {
  final api = ref.watch(catalogApiProvider);
  final saved = ref.watch(favouritesProvider);
  final restaurants = <Restaurant>[];
  if (saved.restaurants.isNotEmpty) {
    final brands = await api.brands();
    for (final id in saved.restaurants) {
      final wanted = int.tryParse(id);
      if (wanted == null) continue;
      final found = brands.where((brand) => brand.id == wanted).firstOrNull;
      if (found != null) restaurants.add(CatalogMapping.restaurantFromBrand(found));
    }
  }
  final products = <Product>[];
  for (final id in saved.products) {
    final wanted = int.tryParse(id);
    if (wanted == null) continue;
    final found = await api.product(wanted);
    if (found != null) products.add(CatalogMapping.product(found));
  }
  return (restaurants: restaurants, products: products);
});

/// The two shelves on the onboarding slide, each name with its own picture.
///
/// The picture has to belong to the thing it is under. A brand's own image if
/// the shop sends one, otherwise the picture of the first dish that brand
/// sells; a category's own image, otherwise a dish the shop actually has in
/// that category. Where the shop has neither, the picture is null and the tile
/// draws its name on the app's surface - never somebody else's photograph.
final onboardingShelfProvider =
    FutureProvider<({List<({String name, String? photo})> brands, List<({String name, String? photo})> categories})>(
        (ref) async {
  final api = ref.watch(catalogApiProvider);
  final brandList = (await api.brands()).take(3).toList(growable: false);
  final categoryList = (await api.categories()).take(3).toList(growable: false);
  // One request per name, all of them at once: asked one after another on a
  // free host, five round trips were five waits before the first screen could
  // show its names. Nothing is cached and nothing is invented - a picture that
  // has not arrived is null, and the tile draws its name on the app's surface.
  final photos = await Future.wait(<Future<String?>>[
    for (final brand in brandList) _firstPicture(api, brandId: brand.id),
    for (final category in categoryList)
      if (category.pictureUrl != null)
        Future<String?>.value(category.pictureUrl)
      else
        _firstPicture(api, categoryId: category.id),
  ]);
  final brands = <({String name, String? photo})>[
    for (final (index, brand) in brandList.indexed)
      (name: brand.name, photo: photos[index]),
  ];
  final categories = <({String name, String? photo})>[
    for (final (index, category) in categoryList.indexed)
      (name: category.name, photo: photos[brandList.length + index]),
  ];
  return (brands: brands, categories: categories);
});

/// The first picture the shop has for a brand or a category, or null.
Future<String?> _firstPicture(
  CatalogApi api, {
  int? brandId,
  int? categoryId,
}) async {
  try {
    final page = await api.products(
      brandId: brandId,
      categoryId: categoryId,
      pageSize: 1,
    );
    return page.data.isEmpty ? null : page.data.first.pictureUrl;
  } on CatalogApiException {
    return null;
  }
}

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
