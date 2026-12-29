// Two things the walk found that no harness was watching.
//
// 1. When the shop cannot be reached the home page used to print one sentence
//    and then still draw the Categories, Brands and Popular headings over
//    nothing. A heading with a void under it reads as a screen that stopped
//    drawing. The sections are the shop's, so when the shop is not there they
//    do not render, and Try again brings them back.
// 2. A search is a place: the words travel in the address, so a reload or a
//    copied link asks the shop the same question.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/catalog_api.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

void main() {
  testWidgets('a shop that cannot be reached leaves no empty headings', (
    tester,
  ) async {
    useTallPhone(tester);
    var down = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allProductsProvider.overrideWith((ref) async {
            if (down) throw const ApiException('offline', 'The shop could not be reached.');
            return const <Product>[];
          }),
          brandsProvider.overrideWith((ref) async {
            if (down) throw const ApiException('offline', 'The shop could not be reached.');
            return const <ApiBrand>[];
          }),
          categoriesProvider.overrideWith((ref) async {
            if (down) throw const ApiException('offline', 'The shop could not be reached.');
            return const <ApiCategory>[];
          }),
          brandCountsProvider.overrideWith((ref) async => <int, int>{}),
          categoryCountsProvider.overrideWith((ref) async => <String, int>{}),
        ],
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: appRouter(initialLocation: AppRoutes.home),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('The shop could not be reached'),
      findsOneWidget,
    );
    expect(find.text('Categories'), findsNothing);
    expect(find.text('Brands'), findsNothing);
    expect(find.textContaining('Popular'), findsNothing);

    // Try again asks the shop again, and the sections come back with it.
    down = false;
    await tester.tap(find.text('Try again').first);
    await tester.pumpAndSettle();

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Brands'), findsOneWidget);
  });

  testWidgets('a search address asks the shop the same question', (
    tester,
  ) async {
    // The address is the evidence, and so is what the shop was asked: a cold
    // load of a search address must put the words in the address, in the
    // screen's title and in the question sent to the shop.
    final asked = <String>[];
    final api = CatalogApi(
      client: MockClient((request) async {
        asked.add(request.url.query);
        return http.Response(
          '{"page_Index":1,"page_Size":20,"count":0,"data":[]}',
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      }),
    );
    useTallPhone(tester);
    final router = appRouter(
      initialLocation: '${AppRoutes.filterCategory}?q=latte',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [catalogApiProvider.overrideWithValue(api)],
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.queryParameters['q'],
      'latte',
    );
    expect(find.text('latte'), findsWidgets);
    expect(
      asked.any((String q) => q.contains('Search=latte')),
      isTrue,
      reason: 'the shop was asked: $asked',
    );
  });
}
