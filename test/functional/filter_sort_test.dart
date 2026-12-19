import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

/// The sort chips, proven against a list whose order visibly changes.
///
/// A sort that does not sort is the same lie as a button that does not press,
/// and the sweep could only report that tapping Price changed nothing. These
/// four products are deliberately not in price order, so a sort that works has
/// to move them.
void main() {
  final products = <Product>[
    Catalog.productById('maki-rolls'), // 220
    Catalog.productById('vanilla-latte'), // 120
    Catalog.productById('dark-chocolate-mocha'), // 145
  ];

  Future<void> pump(WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [cartProvider.overrideWith((ref) => CartModel())],
        child: Builder(
          builder: (context) => MediaQuery(
            // The categories rail drifts while it is on screen, so a screen
            // carrying it never settles; the platform's reduced-motion setting
            // is the same switch, and the drift has its own test without it.
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: GoRouter(
            initialLocation: '/screen',
            routes: <RouteBase>[
              GoRoute(
                path: '/screen',
                builder: (context, state) =>
                    FilterScreen(title: 'Everything', products: products),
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

  /// The order the cards are drawn in, read from the screen rather than from
  /// the widget's own state.
  List<String> order(WidgetTester tester) => tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .where((s) => products.any((p) => p.name == s))
      .toList();

  testWidgets('Relevance keeps the order the list arrived in', (tester) async {
    await pump(tester);
    expect(order(tester).first, products.first.name);
  });

  testWidgets('Price reorders the list by price, cheapest first', (
    tester,
  ) async {
    await pump(tester);
    final before = order(tester);
    await tester.tap(find.text('Price').first);
    await tester.pumpAndSettle();
    final after = order(tester);

    expect(after, isNot(before), reason: 'the list has to move');
    expect(after.first, 'Vanilla Latte', reason: 'cheapest first');
  });

  testWidgets('the second price chip reorders it the other way', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Price').last);
    await tester.pumpAndSettle();
    expect(order(tester).first, 'Maki Rolls', reason: 'dearest first');
  });

  testWidgets('A to Z sorts by name', (tester) async {
    await pump(tester);
    // The pill bar scrolls, and the last chip sits at its end: bring it into
    // view the way a person would before pressing it.
    await tester.ensureVisible(find.text('A – Z'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A – Z'));
    await tester.pumpAndSettle();
    expect(order(tester).first, 'Dark Chocolate Mocha');
  });
}
