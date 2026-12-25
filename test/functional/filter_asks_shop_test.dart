import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/catalog_api.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

/// A search on the filter screen is the shop's question, not a filter of the
/// page already in memory.
///
/// The screen used to match the words against the list it had been handed, so
/// it could only ever find what was already on it. It asks the shop now, once
/// the typing stops, and this holds that: the words reach the shop as a Search
/// parameter, one request per settled word rather than one per letter, the
/// keyboard's search key asks at once, and an answer with nothing in it names
/// the words that were typed.
void main() {
  final products = <Product>[
    Catalog.productById('maki-rolls'),
    Catalog.productById('vanilla-latte'),
  ];

  /// The shop, counting what it is asked.
  ({CatalogApi api, List<String?> asked}) shop() {
    final asked = <String?>[];
    final rows = <Map<String, Object?>>[
      for (final (int index, Product product) in Catalog.products.indexed)
        <String, Object?>{
          'id': index + 1,
          'name': product.name,
          'description': product.description,
          'price': product.price,
          'brand': product.brand,
          'category': product.category,
          'pictureUrl': null,
        },
    ];
    final api = CatalogApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/brands')) {
          return http.Response('[]', 200);
        }
        if (request.url.path.endsWith('/categories')) {
          return http.Response('[]', 200);
        }
        final search = request.url.queryParameters['Search'];
        asked.add(search);
        final page = search == null || search.trim().isEmpty
            ? rows
            : rows
                  .where(
                    (p) => '${p['name']}'
                        .toLowerCase()
                        .contains(search.trim().toLowerCase()),
                  )
                  .toList(growable: false);
        return http.Response(
          jsonEncode(<String, Object?>{
            'page_Index': 1,
            'page_Size': 20,
            'count': page.length,
            'data': page,
          }),
          200,
          headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    return (api: api, asked: asked);
  }

  Future<void> pump(WidgetTester tester, CatalogApi api) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          catalogApiProvider.overrideWithValue(api),
        ],
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MaterialApp.router(
              theme: AppTheme.light,
              debugShowCheckedModeBanner: false,
              routerConfig: GoRouter(
                initialLocation: '/screen',
                routes: <RouteBase>[
                  GoRoute(
                    path: '/screen',
                    builder: (context, state) => FilterScreen(
                      title: 'Everything',
                      products: products,
                      categoryId: 3,
                    ),
                  ),
                  ...buildRoutes(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String words) async {
    await tester.enterText(find.byType(TextField).first, words);
    await tester.pump();
  }

  testWidgets('the settled words reach the shop as its own search',
      (tester) async {
    final shopNow = shop();
    await pump(tester, shopNow.api);
    // Nothing is asked before anything is typed: the page is the answer the
    // tap already brought.
    expect(shopNow.asked, isEmpty);

    await type(tester, 'maki');
    // Typing alone is not a question yet.
    await tester.pump(const Duration(milliseconds: 120));
    expect(shopNow.asked, isEmpty);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(shopNow.asked, <String?>['maki']);
    expect(find.text('Maki Rolls'), findsOneWidget);
    expect(find.text('Vanilla Latte'), findsNothing);
  });

  testWidgets('the search key asks at once, without waiting for the pause',
      (tester) async {
    final shopNow = shop();
    await pump(tester, shopNow.api);
    await type(tester, 'vanilla');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(shopNow.asked, <String?>['vanilla']);
    expect(find.text('Vanilla Latte'), findsOneWidget);
  });

  testWidgets('an answer with nothing in it names the words in the box',
      (tester) async {
    final shopNow = shop();
    await pump(tester, shopNow.api);
    await type(tester, 'saffron tonic');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('"saffron tonic"'),
      findsOneWidget,
      reason: 'the empty state has to say what was searched for',
    );
  });
}
