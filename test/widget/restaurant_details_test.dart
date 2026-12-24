import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/widgets/rating_badge.dart';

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

  testWidgets('a restaurant the shop does not describe shows no invented fact', (tester) async {
    // The page now reads the shop, and the shop sends a brand's name and its
    // dishes and nothing else: no rating, no delivery fee, no minimum, no
    // hours. What it used to print from the bundled catalogue - "15 EGP
    // delivery", a rating badge, a minimum, an hours chip - is gone rather
    // than shown as a zero. This is the frame a person sees for a brand.
    await pumpScreen(
      tester,
      RestaurantDetailsScreen(
        restaurant: CatalogMapping.restaurantFromBrand(
          const ApiBrand(id: 1, name: 'Starbucks'),
        ),
      ),
    );

    // The name is on the cover and again in the sticky header.
    expect(find.text('Starbucks'), findsNWidgets(2));
    expect(find.text('15 EGP delivery'), findsNothing);
    expect(find.text('Min. EGP 50'), findsNothing);
    expect(find.byType(RatingBadge), findsNothing);
  });
}
