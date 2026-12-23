import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';

import '../support/harness.dart';

void main() {
  testWidgets('the page makes no offer it cannot honour', (tester) async {
    await pumpScreen(
      tester,
      RestaurantDetailsScreen(
        restaurant: Catalog.restaurantById('burger-house'),
      ),
    );

    // The strip that promised free delivery over EGP 100 is gone: there is no
    // checkout to apply it at and no order logic that reads the threshold, so
    // the page does not carry it. See docs/deviations.md.
    expect(find.text('Free delivery on orders over EGP 100'), findsNothing);
    expect(find.text('Apply'), findsNothing);
    expect(find.text('Use code BITE10'), findsNothing);
  });

  testWidgets('the cover states what the chips do not repeat', (tester) async {
    // A fixed instant, because the hours chip is the kitchen's own week read
    // at the clock: Tuesday 20:00, when Burger House trades until 03:00.
    await pumpScreen(
      tester,
      RestaurantDetailsScreen(
        restaurant: Catalog.restaurantById('burger-house'),
      ),
      now: DateTime(2026, 12, 22, 20),
    );

    // The cover carries the name, the rating and its count, the delivery
    // window and the fee; the chips carry the minimum and the hours only.
    // Twice: the cover, and the sticky header that takes over once the cover
    // has scrolled away.
    expect(find.text('Burger House'), findsNWidgets(2));
    expect(find.text('20–30 min'), findsOneWidget);
    expect(find.text('15 EGP delivery'), findsOneWidget);
    expect(find.text('Min. EGP 50'), findsOneWidget);
    expect(find.text('Open until 3:00 AM'), findsOneWidget);
  });
}
