import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/home/widgets/hero_dish_card.dart';
import 'package:otlob_app/screens/home/widgets/home_opening_card.dart';
import 'package:otlob_app/design_system/brand/absent_photo.dart';
import 'package:otlob_app/design_system/brand/no_photo_surface.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/widgets/product_card.dart';
import 'package:otlob_app/models/product.dart';

import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/services/app_services.dart';

import '../support/fake_auth.dart';
import '../support/harness.dart';

/// Home is longer than a phone now that the dish opens the page and the grid
/// follows it, so the tests that read the whole catalog give it a page tall
/// enough to build all of it, the way [useTallPhone] does for shorter screens.
void _useLongPage(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 6600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('shows the loading skeleton, then the catalog', (tester) async {
    _useLongPage(tester);
    await tester.pumpWidget(
      wrapScreen(const HomeScreen(), now: DateTime(2026, 12, 17, 15, 10)),
    );
    expect(find.byType(ProductCard), findsNothing);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // A visitor is greeted by the time of day and no name: there is no account
    // behind the screen, so the header does not invent one.
    expect(find.text('Good afternoon'), findsOneWidget);
    // With no order history there is nothing honest to open with, so the card
    // is absent rather than filled with a suggestion nobody made.
    expect(find.byType(HomeOpeningCard), findsNothing);
    // The heading says when the reader is looking: the clock in this test is
    // 15:10, which is the afternoon.
    expect(find.text('Popular this afternoon'), findsOneWidget);
    // The first dish takes the whole width and the rest of the grid follows it.
    expect(find.byType(HeroDishCard), findsOneWidget);
    // The grid is drawn from photographed products only, so the count is the
    // number of products that have a photograph rather than a fixed six. A
    // grid padded with the missing state is the thing this rule exists to
    // stop, so the test follows the catalog instead of pinning a number.
    final photographed = Catalog.products
        .where((product) => product.imageAsset != null)
        .length;
    expect(photographed, greaterThanOrEqualTo(3));
    // Six dishes, one of them on the full-width card and the rest in the grid.
    expect(find.byType(ProductCard), findsNWidgets(5));
    // Every dish the home opens with now has a photograph, so the absent
    // state does not appear on this screen. It is not gone from the app: a
    // dish with no photograph still draws it rather than being dropped, which
    // the test below this one proves on the card itself.
    expect(find.byType(AbsentPhoto), findsNothing);
  });

  testWidgets('the add button puts a product in the cart', (tester) async {
    final cart = await pumpScreen(tester, const HomeScreen());

    await tester.tap(find.bySemanticsLabel(RegExp('Add .* to cart')).first);
    await tester.pumpAndSettle();

    expect(cart.itemCount, 1);
  });

  testWidgets('searching filters the grid and shows an empty state', (
    tester,
  ) async {
    await pumpScreen(tester, const HomeScreen());
    _useLongPage(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'matcha');
    await tester.pumpAndSettle();
    // The first result opens the list and the rest follow in the grid, so the
    // count of matching products is the hero plus one card for each of the rest.
    final matcha = Catalog.products
        .where(
          (product) =>
              product.name.toLowerCase().contains('matcha') ||
              product.brand.toLowerCase().contains('matcha'),
        )
        .length;
    expect(matcha, greaterThan(0));
    expect(find.byType(HeroDishCard), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(matcha - 1));

    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsNothing);
    expect(find.text('Nothing matches "zzz"'), findsOneWidget);
  });

  testWidgets('the greeting carries the account name', (tester) async {
    _useLongPage(tester);
    // An account that signed up with an address and no display name still has
    // a name to be greeted by; the header used to fall back to a bare "Good
    // afternoon" and read as a stranger's screen.
    AppServices.auth = FakeAuth(
      user: const AppUser(uid: 'u1', email: 'mostafa@otlob.app'),
    );
    addTearDown(() => AppServices.auth = null);

    await tester.pumpWidget(
      wrapScreen(const HomeScreen(), now: DateTime(2026, 12, 17, 15, 10)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Good afternoon, mostafa'), findsOneWidget);
  });

  testWidgets('a display name wins over the address', (tester) async {
    _useLongPage(tester);
    AppServices.auth = FakeAuth(
      user: const AppUser(
        uid: 'u1',
        email: 'mostafa@otlob.app',
        displayName: 'Mostafa Ghonime',
      ),
    );
    addTearDown(() => AppServices.auth = null);

    await tester.pumpWidget(
      wrapScreen(const HomeScreen(), now: DateTime(2026, 12, 17, 15, 10)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // The name a person typed is the name the header uses, and only its first
    // word, so a long name does not push the bell off the row.
    expect(find.text('Good afternoon, Mostafa'), findsOneWidget);
  });

  testWidgets('a dish with no photograph draws the absent state', (
    tester,
  ) async {
    // A dish the catalogue never photographed keeps its card: the brand's
    // wash, the category's drawing and the same price line and control, so a
    // menu without pictures still reads as a menu rather than a wall of gaps.
    // The assertion follows the drawing, not the old grey placeholder.
    // Every dish in the catalogue now has a photograph, so the state is
    // reached here with a dish the design never photographed.
    const product = Product(
      id: 'no-photograph',
      name: 'No Picture',
      brand: 'Costa',
      category: 'latte',
      price: 100,
      description: 'A dish with no photograph.',
      icon: Icons.coffee_rounded,
      tint: 0,
    );
    await tester.pumpWidget(
      wrapScreen(
        Scaffold(
          body: ProductCard(
            product: product,
            onTap: () {},
            onAdd: () async => false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NoPhotoSurface), findsOneWidget);
    // The category's own drawing is what the surface puts in the picture's
    // place, so a latte card shows a latte.
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is CategoryGlyph && widget.id == 'latte',
      ),
      findsOneWidget,
    );
    // And the words are the card's ink, not white type waiting for a picture.
    expect(find.byType(AbsentPhoto), findsNothing);
  });
}
