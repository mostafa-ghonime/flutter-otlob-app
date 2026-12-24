import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

void main() {
  Widget app() {
    // The screens navigate through the router, so the test mounts one and
    // gives it stub destinations to land on.
    // The onboarding names the shop's brands and categories, so it is given
    // the shop's answers the way every other screen is.
    return ProviderScope(
      overrides: [
        catalogApiProvider.overrideWithValue(fixtureCatalogApi()),
        brandsProvider.overrideWith((ref) async => fixtureBrands()),
        categoriesProvider.overrideWith((ref) async => fixtureCategories()),
        onboardingShelfProvider.overrideWith((ref) async => (
          brands: <({String name, String? photo})>[
            for (final brand in fixtureBrands().take(3))
              (name: brand.name, photo: null),
          ],
          categories: <({String name, String? photo})>[
            for (final category in fixtureCategories().take(3))
              (name: category.name, photo: null),
          ],
        )),
      ],
      child: MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: GoRouter(
        initialLocation: AppRoutes.onboarding,
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.onboarding,
            builder: (context, state) => const OnboardingScreen(),
          ),
          GoRoute(
            path: AppRoutes.login,
            builder: (context, state) =>
                const Scaffold(body: Text('login screen')),
          ),
          GoRoute(
            path: AppRoutes.signup,
            builder: (context, state) =>
                const Scaffold(body: Text('signup screen')),
          ),
        ],
      ),
    ),
    );
  }

  testWidgets('walks through the three pages and lands on login', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(app());

    expect(find.text('Your favourite coffee,\ndelivered fast'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Browse brands &\ncategories you love'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Ready when\nyou are'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('login screen'), findsOneWidget);
  });

  testWidgets('skip jumps straight to login', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app());

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('login screen'), findsOneWidget);
  });
}
