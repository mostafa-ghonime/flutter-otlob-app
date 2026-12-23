import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/core/opening_hours.dart';
import 'package:otlob_app/data/catalog.dart';

void main() {
  // The badge is the one place a reader is told whether they can order, so the
  // cases below are the ones that were wrong: a kitchen that trades past
  // midnight, one that shut at midnight, and a day off.
  final burger = Catalog.restaurantById('burger-house');
  final luigi = Catalog.restaurantById('luigis-oven');
  final sakura = Catalog.restaurantById('sakura-house');

  test('a kitchen trading past midnight is open in the small hours', () {
    final status = openingStatusAt(burger, DateTime(2026, 12, 23, 1, 18));
    expect(status.isOpen, isTrue);
    expect(status.label, 'Open until 3:00 AM');
  });

  test('a kitchen that shut at midnight is not open at 01:18', () {
    final status = openingStatusAt(luigi, DateTime(2026, 12, 23, 1, 18));
    expect(status.isOpen, isFalse);
    expect(status.label, 'Closed \u00b7 opens 12:00 PM');
  });

  test('a closing time of midnight is a word', () {
    final status = openingStatusAt(luigi, DateTime(2026, 12, 22, 23, 30));
    expect(status.isOpen, isTrue);
    expect(status.label, 'Open until midnight');
  });

  test('a day off names the day the kitchen opens again', () {
    // Monday 20:00. Sakura House does not trade on Mondays.
    final status = openingStatusAt(sakura, DateTime(2026, 12, 21, 20));
    expect(status.isOpen, isFalse);
    expect(status.label, 'Closed \u00b7 opens Tuesday 12:00 PM');
  });

  test('a kitchen closed before it opens names today', () {
    final status = openingStatusAt(burger, DateTime(2026, 12, 22, 9));
    expect(status.isOpen, isFalse);
    expect(status.label, 'Closed \u00b7 opens 11:00 AM');
  });
}
