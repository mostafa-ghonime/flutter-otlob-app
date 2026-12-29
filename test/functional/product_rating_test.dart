// Stars that belong to the person, not to the shop.
//
// The shop serves no ratings, so these are the reader's own, kept on the device
// under their account. What this file measures: a tap fills the stars, the
// rating is there when the screen is opened again, another account sees its own
// ratings and not this one's, nobody signed in sees no stars at all, and there
// is no average or count anywhere on it.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/product/api_product_screen.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/ratings_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/product_rating.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/harness.dart';

/// A shop session that is simply there.
class _SignedIn extends ApiSession {
  @override
  AccountUser? build() => const AccountUser(
    displayName: 'Reviewer',
    email: 'reviewer@bite.app',
    token: 'token',
  );
}

Future<void> pumpRating(
  WidgetTester tester, {
  required String? owner,
  int productId = 9,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [ratingsOwnerProvider.overrideWithValue(owner)],
      child: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: ProductRating(productId: productId)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

int filledStars(WidgetTester tester) =>
    find.byIcon(Icons.star_rounded).evaluate().length;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('a tap fills the stars, and the rating is there next time', (
    tester,
  ) async {
    await pumpRating(tester, owner: 'shop:reviewer@bite.app');
    expect(filledStars(tester), 0);
    expect(find.text('YOUR RATING'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(3));
    await tester.pumpAndSettle();
    expect(filledStars(tester), 4, reason: 'the fourth star is the rating');

    // The screen opened again, from the same device.
    await pumpRating(tester, owner: 'shop:reviewer@bite.app');
    expect(filledStars(tester), 4);
  });

  testWidgets("another account does not inherit the first one's stars", (
    tester,
  ) async {
    await pumpRating(tester, owner: 'shop:first@bite.app');
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(4));
    await tester.pumpAndSettle();
    expect(filledStars(tester), 5);

    await pumpRating(tester, owner: 'shop:second@bite.app');
    expect(filledStars(tester), 0);

    await pumpRating(tester, owner: 'shop:first@bite.app');
    expect(filledStars(tester), 5, reason: 'the first account keeps its own');
  });

  testWidgets('nobody signed in sees no stars at all', (tester) async {
    await pumpRating(tester, owner: null);

    expect(find.text('YOUR RATING'), findsNothing);
    expect(find.byIcon(Icons.star_outline_rounded), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
  });

  testWidgets('tapping the star that is already the rating takes it back', (
    tester,
  ) async {
    await pumpRating(tester, owner: 'shop:reviewer@bite.app');
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(1));
    await tester.pumpAndSettle();
    expect(filledStars(tester), 2);

    await tester.tap(find.byIcon(Icons.star_rounded).at(1));
    await tester.pumpAndSettle();
    expect(filledStars(tester), 0);
  });

  testWidgets('no average, no count, no number of raters anywhere', (
    tester,
  ) async {
    await pumpRating(tester, owner: 'shop:reviewer@bite.app');
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(2));
    await tester.pumpAndSettle();

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .join(' ');
    expect(texts, contains('YOUR RATING'));
    // Nothing that reads like a figure about other people.
    expect(RegExp(r'\d\.\d').hasMatch(texts), isFalse);
    expect(texts.toLowerCase(), isNot(contains('review')));
    expect(texts.toLowerCase(), isNot(contains('raters')));
  });

  testWidgets('the dish page carries the stars, from the real screen', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiSessionProvider.overrideWith(_SignedIn.new),
          catalogApiProvider.overrideWithValue(fixtureCatalogApi()),
        ],
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: appRouter(initialLocation: '/product/9'),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.byType(ApiProductScreen), findsOneWidget);
    expect(find.byType(ProductRating), findsOneWidget);
    expect(find.text('YOUR RATING'), findsOneWidget);
  });
}
