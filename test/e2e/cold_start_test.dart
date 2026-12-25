import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/product/api_product_screen.dart';
import 'package:otlob_app/screens/splash/splash_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';
import '../support/fake_orders.dart';
import '../support/harness.dart';

/// The whole path, the way a person meets it on a fresh install: no launch
/// memory, no cached places, no session, and a store that is not Firestore.
void main() {
  late FakeAuth auth;
  late FakeOrders orders;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    auth = FakeAuth();
    orders = FakeOrders();
    AppServices.auth = auth;
    AppServices.orders = orders;
    AppServices.ready.value = true;
  });

  tearDown(() {
    AppServices.auth = null;
    AppServices.orders = null;
  });

  testWidgets('a fresh install reaches a placed order', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) => auth),
          // The screens read the shop, so the walk is served the shop's
          // shapes. Without this the home screen has no dishes to tap and the
          // walk would be testing an error state.
          catalogApiProvider.overrideWithValue(fixtureCatalogApi()),
          // The dishes the walk taps are the shop's own shapes, numbered the
          // way the shop numbers them. The bundled catalogue used to stand in
          // here, which let this walk pass while the app drew dishes the shop
          // does not serve.
          allProductsProvider.overrideWith(
            (ref) async => CatalogMapping.products(
              await fixtureCatalogApi().allProducts(),
            ),
          ),
          brandsProvider.overrideWith((ref) async => fixtureBrands()),
          categoriesProvider.overrideWith((ref) async => fixtureCategories()),
          brandCountsProvider.overrideWith((ref) async => fixtureBrandCounts()),
          categoryCountsProvider.overrideWith((ref) async => fixtureCategoryCounts()),
        ],
        child: Builder(
          builder: (context) => MediaQuery(
            // The home screen carries the drifting category rail and the
            // auto-advancing banner, both designed to run for as long as they
            // are on screen. This walk is about the order path, so it runs in
            // the state a person who asked for reduced motion gets: the
            // screens stand still and every step is still the real step.
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MaterialApp.router(
              theme: AppTheme.light,
              debugShowCheckedModeBanner: false,
              routerConfig: createRouter(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    // The splash holds for its own length, which is a constant on the screen
    // rather than a number in this test: a longer opening must not read here
    // as a broken one.
    // The hold, then the screen behind it: the handover waits for the next
    // screen's photographs, so the clock has to cover that too.
    await tester.pump(kSplashOpening + const Duration(milliseconds: 200));
    // A second pump for the work the handover starts on its own clock: the
    // photographs it waits for are decoded after the hold has already fired.
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'reviewer@bite.app',
    );
    await tester.enterText(find.byType(TextFormField).last, 'secret123');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    // The promo card on home is tall, so the first dish card starts below the
    // fold; a blind tap at its centre would miss it. Scroll it in, as a person
    // would, then tap it.
    await tester.scrollUntilVisible(
      find.byType(ProductCard).first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ProductCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(ApiProductScreen), findsOneWidget);
    // The shop's dish screen names the price on its own button, so the tap is
    // by the widget rather than by a fixed string.
    await tester.tap(find.textContaining('Add to cart').first);
    await tester.pumpAndSettle();

    // Back through the screen's own control, the way a person leaves a dish.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart').last);
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);

    // No waiting for the snackbar to leave: it floats clear of the bottom bar
    // now, so it cannot swallow this tap while it is on screen.
    await tester.tap(find.widgetWithText(PrimaryButton, 'Place order'));
    await tester.pumpAndSettle();

    // The order is the shop's now. A person who signed in with GitHub has no
    // shop session yet, so the walk ends where the app actually ends it: one
    // sentence at the order they are already placing, with the sign-in that
    // carries the cart across. Nothing is written to the old store - the
    // gateway the app used to save through is not called at all.
    expect(find.text('Sign in to place your order'), findsOneWidget);
    expect(
      find.text('Your cart is ready. Sign in with your email to finish the order.'),
      findsOneWidget,
    );
    expect(orders.saved, isEmpty);
  });
}
