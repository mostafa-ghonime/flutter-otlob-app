import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';

import '../support/harness.dart';

void main() {
  testWidgets('the offer strip carries the frame\'s line, not a code',
      (WidgetTester tester) async {
    await pumpScreen(
      tester,
      RestaurantDetailsScreen(restaurant: Catalog.restaurantById('burger-house')),
    );

    expect(find.text('Free delivery on orders over EGP 100'), findsOneWidget);
    expect(find.text('Apply'), findsOneWidget);
    expect(find.text('Use code BITE10'), findsNothing);
  });
}
