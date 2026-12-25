import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:otlob_app/data/api/api_config.dart';
import 'package:otlob_app/models/catalog_api_models.dart';

/// Thrown when the catalogue cannot be read. It carries a code as well as a
/// sentence so a screen can tell a slow host from a refused one, and say which.
class CatalogApiException implements Exception {
  const CatalogApiException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'CatalogApiException($code: $message)';
}

/// The catalogue, over HTTP.
///
/// Every call goes through [_get], so the base address, the timeout, the status
/// check and the decode live in one place and a screen never builds a URL.
class CatalogApi {
  CatalogApi({http.Client? client, String? baseUrl, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client(),
      _baseUrl = (baseUrl ?? catalogBaseUrl).replaceAll(RegExp(r'/+$'), '');

  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;

  String get baseUrl => _baseUrl;

  /// The seven brands, which the app shows as the restaurants.
  Future<List<ApiBrand>> brands() async {
    final body = await _get('/api/Products/brands');
    if (body is! List) {
      throw const CatalogApiException('shape', 'The brand list came back in a shape the app does not read.');
    }
    final brands = <ApiBrand>[];
    for (final entry in body) {
      if (entry is! Map<String, Object?>) continue;
      final brand = ApiBrand.fromJson(entry);
      if (brand != null) brands.add(brand);
    }
    return brands;
  }

  /// The eight categories, which the app shows as the tabs inside a brand.
  Future<List<ApiCategory>> categories() async {
    final body = await _get('/api/Products/categories');
    if (body is! List) {
      throw const CatalogApiException('shape', 'The category list came back in a shape the app does not read.');
    }
    final categories = <ApiCategory>[];
    for (final entry in body) {
      if (entry is! Map<String, Object?>) continue;
      final category = ApiCategory.fromJson(entry);
      if (category != null) categories.add(category);
    }
    return categories;
  }

  /// One page of products.
  ///
  /// The search and the brand and category filters are the API's own
  /// parameters: with server-side paging, filtering in memory would filter one
  /// page and call it the catalogue.
  Future<ProductPage> products({
    int pageIndex = 1,
    int pageSize = catalogMaxPageSize,
    String? search,
    String? sort,
    int? brandId,
    int? categoryId,
  }) async {
    final query = <String, String>{
      // The shop answers 500 for page 0 and for a negative index, so the app
      // never sends one: a page is counted from one.
      'PageIndex': '${pageIndex < 1 ? 1 : pageIndex}',
      'PageSize': '${pageSize.clamp(1, catalogMaxPageSize)}',
      if (search != null && search.trim().isNotEmpty) 'Search': search.trim(),
      if (sort != null && sort.isNotEmpty) 'sort': sort,
      if (brandId != null) 'brandId': '$brandId',
      if (categoryId != null) 'categoryId': '$categoryId',
    };
    final body = await _get('/api/Products', query);
    if (body is! Map<String, Object?>) {
      throw const CatalogApiException('shape', 'The product list came back in a shape the app does not read.');
    }
    final page = ProductPage.fromJson(body);
    if (page == null) {
      throw const CatalogApiException('shape', 'The product list came back in a shape the app does not read.');
    }
    return page;
  }

  /// Every product a query has, page by page.
  ///
  /// The API caps a page at twenty, so this walks the pages rather than
  /// pretending one request can carry seventy-four products.
  Future<List<ApiProduct>> allProducts({
    String? search,
    String? sort,
    int? brandId,
    int? categoryId,
    int? limit,
  }) async {
    final collected = <ApiProduct>[];
    var pageIndex = 1;
    while (true) {
      final page = await products(
        pageIndex: pageIndex,
        search: search,
        sort: sort,
        brandId: brandId,
        categoryId: categoryId,
      );
      collected.addAll(page.data);
      if (limit != null && collected.length >= limit) {
        return collected.take(limit).toList(growable: false);
      }
      if (!page.hasMore || page.data.isEmpty) {
        break;
      }
      pageIndex += 1;
    }
    return collected;
  }

  /// One product, or null when the API says it does not exist.
  Future<ApiProduct?> product(int id) async {
    try {
      final body = await _get('/api/Products/$id');
      if (body is! Map<String, Object?>) {
        throw const CatalogApiException('shape', 'The product came back in a shape the app does not read.');
      }
      return ApiProduct.fromJson(body);
    } on CatalogApiException catch (error) {
      if (error.code == 'notFound') {
        return null;
      }
      rethrow;
    }
  }

  Future<Object?> _get(String path, [Map<String, String>? query]) async {
    final uri = Uri.parse(
      '$_baseUrl$path',
    ).replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const <String, String>{'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException {
      throw const CatalogApiException('timeout', 'The catalogue took too long to answer.');
    } on Object {
      throw const CatalogApiException('offline', 'The catalogue could not be reached.');
    }

    if (response.statusCode == 404) {
      throw const CatalogApiException('notFound', 'The catalogue has nothing at that address.');
    }
    if (response.statusCode != 200) {
      throw CatalogApiException('status', 'The catalogue answered ${response.statusCode}.');
    }

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const CatalogApiException('parse', 'The catalogue answered in a shape the app does not read.');
    }
  }

  void close() => _client.close();
}
