import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

/// The category tabs stay where they are while the menu moves under them.
///
/// A menu with five categories is a page you read by jumping between them; if
/// the tabs scroll away, every jump starts with a scroll back to the top. The
/// test measures the row's own position rather than trusting the widget tree,
/// because "pinned" is a fact about where it lands on the screen.
void main() {
  testWidgets('the category tabs hold their place while the menu scrolls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 560) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: GoRouter(
            initialLocation: '/screen',
            routes: <RouteBase>[
              GoRoute(
                path: '/screen',
                builder: (BuildContext context, GoRouterState state) =>
                    RestaurantDetailsScreen(
                      restaurant: Catalog.restaurants.first,
                    ),
              ),
              ...buildRoutes(),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final tab = find.text('Popular').first;
    expect(tab, findsOneWidget, reason: 'every menu carries the Popular tab');

    final before = tester.getTopLeft(tab).dy;
    final headerBefore = tester
        .getTopLeft(find.text('Popular Items'))
        .dy;

    // Scroll the page the way a person would, by dragging the list.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    final pinned = tester.getTopLeft(tab).dy;
    final headerAfter = tester.getTopLeft(find.text('Popular Items')).dy;

    // Once it has met the top of the viewport the row stops, so a second
    // scroll moves the menu and leaves the row where it is. That difference
    // is the whole claim: the row stays put while the list under it travels.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -160));
    await tester.pumpAndSettle();
    final stillPinned = tester.getTopLeft(tab).dy;

    expect(
      headerAfter,
      lessThan(headerBefore),
      reason: 'the section header has to move for this to prove anything',
    );
    expect(pinned, lessThan(before), reason: 'the row met the top of the view');
    expect(
      stillPinned,
      closeTo(pinned, 0.5),
      reason: 'the tabs are pinned, so they cannot travel with the menu',
    );
  });
}
