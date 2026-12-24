// The catalogue client, against recorded responses.
//
// Nothing here touches the network: each test hands the client a body shaped
// exactly like the live API's, so a change in the mapping shows up as a failing
// test rather than as a screen that quietly shows nothing.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:otlob_app/data/api/catalog_api.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> _product(int id, {String name = 'Cake', int brand = 1}) =>
    <String, Object?>{
      'id': id,
      'name': name,
      'description': 'Lorem ipsum.',
      'pictureUrl': 'https://example.test/p$id.png',
      'price': 15.0,
      'brandId': brand,
      'brand': 'Starbucks',
      'categoryId': 6,
      'category': 'Cake',
    };

void main() {
  test('reads the seven brands as id and name', () async {
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        expect(request.url.path, '/api/Products/brands');
        return _json(<Object>[
          <String, Object?>{'name': 'Starbucks', 'id': 1},
          <String, Object?>{'name': 'Costa', 'id': 2},
        ]);
      }),
    );
    final brands = await api.brands();
    expect(brands.map((b) => b.name), <String>['Starbucks', 'Costa']);
    expect(brands.map((b) => b.id), <int>[1, 2]);
  });

  test('reads the eight categories, keeping their pictures', () async {
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async => _json(<Object>[
        <String, Object?>{
          'name': 'Cake',
          'pictureUrl': 'https://example.test/cake.jpg',
          'id': 6,
        },
      ])),
    );
    final categories = await api.categories();
    expect(categories.single.name, 'Cake');
    expect(categories.single.pictureUrl, 'https://example.test/cake.jpg');
  });

  test('a page carries its own index, size and the total count', () async {
    late Uri seen;
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        seen = request.url;
        return _json(<String, Object?>{
          'page_Index': 2,
          'page_Size': 20,
          'count': 74,
          'data': <Object>[_product(21)],
        });
      }),
    );
    final page = await api.products(pageIndex: 2);
    expect(page.pageIndex, 2);
    expect(page.count, 74);
    expect(page.data.single.id, 21);
    // Page two of four: there is more.
    expect(page.hasMore, isTrue);
    expect(seen.queryParameters['PageIndex'], '2');
    expect(seen.queryParameters['PageSize'], '20');
  });

  test('the search and the filters are the API parameters, not a local filter', () async {
    late Uri seen;
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        seen = request.url;
        return _json(<String, Object?>{
          'page_Index': 1,
          'page_Size': 20,
          'count': 0,
          'data': <Object>[],
        });
      }),
    );
    await api.products(search: 'caribou', brandId: 6, categoryId: 6, sort: 'price');
    expect(seen.queryParameters['Search'], 'caribou');
    expect(seen.queryParameters['brandId'], '6');
    expect(seen.queryParameters['categoryId'], '6');
    expect(seen.queryParameters['sort'], 'price');
  });

  test('a page size above the cap is asked for as the cap', () async {
    late Uri seen;
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        seen = request.url;
        return _json(<String, Object?>{
          'page_Index': 1,
          'page_Size': 20,
          'count': 0,
          'data': <Object>[],
        });
      }),
    );
    await api.products(pageSize: 100);
    expect(seen.queryParameters['PageSize'], '20');
  });

  test('walking every page gets the whole catalogue and stops at the end', () async {
    var calls = 0;
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        calls += 1;
        final index = int.parse(request.url.queryParameters['PageIndex']!);
        final start = (index - 1) * 20;
        final items = <Object>[
          for (var i = start; i < start + 20 && i < 74; i++) _product(i + 1),
        ];
        return _json(<String, Object?>{
          'page_Index': index,
          'page_Size': 20,
          'count': 74,
          'data': items,
        });
      }),
    );
    final all = await api.allProducts();
    expect(all.length, 74);
    expect(calls, 4);
  });

  test('a missing product is absent, not an error', () async {
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient(
        (request) async =>
            _json(<String, Object?>{'statusCode': 404, 'message': 'Resource Not Found'}, 404),
      ),
    );
    expect(await api.product(999999), isNull);
  });

  test('a refused status is its own code, with the number in the sentence', () async {
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async => _json(<String, Object?>{}, 500)),
    );
    await expectLater(
      api.products(),
      throwsA(
        isA<CatalogApiException>()
            .having((e) => e.code, 'code', 'status')
            .having((e) => e.message, 'message', contains('500')),
      ),
    );
  });

  test('a body that is not the shape is a parse failure, not a crash', () async {
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async => http.Response('<html>nope</html>', 200)),
    );
    await expectLater(
      api.products(),
      throwsA(isA<CatalogApiException>().having((e) => e.code, 'code', 'parse')),
    );
  });

  test('an unreachable host is offline, not a timeout', () async {
    final api = CatalogApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async => throw const SocketishError()),
    );
    await expectLater(
      api.brands(),
      throwsA(isA<CatalogApiException>().having((e) => e.code, 'code', 'offline')),
    );
  });
}

/// Stands in for a socket failure without importing dart:io into a test that
/// also runs on the web.
class SocketishError implements Exception {
  const SocketishError();
}
