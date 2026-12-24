/// The catalogue as the API sends it.
///
/// These are the wire shapes, kept separate from the app's own models on
/// purpose: the API has no restaurant, no menu section and no item options, and
/// a model that pretended otherwise would invite a screen to show a rating
/// nobody measured. What the API does not send is absent here, not defaulted.
library;

/// A brand, which the app shows as a restaurant.
class ApiBrand {
  const ApiBrand({required this.id, required this.name});

  final int id;
  final String name;

  static ApiBrand? fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! num || name is! String || name.trim().isEmpty) {
      return null;
    }
    return ApiBrand(id: id.toInt(), name: name.trim());
  }
}

/// A product category, which the app shows as the tabs inside a brand.
class ApiCategory {
  const ApiCategory({
    required this.id,
    required this.name,
    this.pictureUrl,
  });

  final int id;
  final String name;
  final String? pictureUrl;

  static ApiCategory? fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! num || name is! String || name.trim().isEmpty) {
      return null;
    }
    return ApiCategory(
      id: id.toInt(),
      name: name.trim(),
      pictureUrl: _text(json['pictureUrl']),
    );
  }
}

/// One product, exactly as the API describes it.
class ApiProduct {
  const ApiProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.brandId,
    required this.brand,
    required this.categoryId,
    required this.category,
    this.pictureUrl,
  });

  final int id;
  final String name;
  final String description;

  /// No currency on the wire. The app formats it as EGP, which is the app's
  /// decision, not the API's claim.
  final num price;

  final int brandId;
  final String brand;
  final int categoryId;
  final String category;
  final String? pictureUrl;

  static ApiProduct? fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    final price = json['price'];
    if (id is! num || name is! String || price is! num) {
      return null;
    }
    return ApiProduct(
      id: id.toInt(),
      name: name.trim(),
      description: _text(json['description']) ?? '',
      price: price,
      brandId: (json['brandId'] as num?)?.toInt() ?? 0,
      brand: _text(json['brand']) ?? '',
      categoryId: (json['categoryId'] as num?)?.toInt() ?? 0,
      category: _text(json['category']) ?? '',
      pictureUrl: _text(json['pictureUrl']),
    );
  }
}

/// One page of products, with the count the API says the whole result has.
class ProductPage {
  const ProductPage({
    required this.pageIndex,
    required this.pageSize,
    required this.count,
    required this.data,
  });

  final int pageIndex;
  final int pageSize;

  /// How many products the query has in total, not how many are on this page.
  final int count;
  final List<ApiProduct> data;

  /// Whether there is another page after this one.
  bool get hasMore => pageIndex * pageSize < count;

  static ProductPage? fromJson(Map<String, Object?> json) {
    final data = json['data'];
    if (data is! List) {
      return null;
    }
    final products = <ApiProduct>[];
    for (final entry in data) {
      if (entry is! Map<String, Object?>) continue;
      final product = ApiProduct.fromJson(entry);
      if (product != null) products.add(product);
    }
    return ProductPage(
      pageIndex: (json['page_Index'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_Size'] as num?)?.toInt() ?? products.length,
      count: (json['count'] as num?)?.toInt() ?? products.length,
      data: products,
    );
  }
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
