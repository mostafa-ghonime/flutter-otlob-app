import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/core/day_part.dart';
import 'package:otlob_app/utils/currency.dart';

void main() {
  group('formatEgp', () {
    test('writes whole pounds without decimals', () {
      expect(formatEgp(180), '180 EGP');
      expect(formatEgp(0), '0 EGP');
    });

    test('keeps two decimals when the amount has them', () {
      expect(formatEgp(12.5), '12.50 EGP');
    });
  });

  test('formatDate prints the day, short month and year', () {
    expect(formatDate(DateTime(2026, 8, 15)), '15 Aug 2026');
  });

  group('greetingFor', () {
    test('changes across the day', () {
      expect(greetingFor(DateTime(2026, 8, 15, 8)), 'Good morning');
      expect(greetingFor(DateTime(2026, 8, 15, 14)), 'Good afternoon');
      expect(greetingFor(DateTime(2026, 8, 15, 21)), 'Good evening');
    expect(greetingFor(DateTime(2026, 8, 15, 1, 18)), 'Hello');
    expect(greetingFor(DateTime(2026, 8, 15, 4, 59)), 'Hello');
    expect(greetingFor(DateTime(2026, 8, 15, 5)), 'Good morning');
    });
  });

  test('formatReviews prints the way the frames write a count', () {
    expect(formatReviews(340), '340');
    expect(formatReviews(500), '500+');
    expect(formatReviews(1240), '1.2k');
  });

  test('the banner never promises a meal at the wrong hour', () {
    // Half past three in the morning: dinner was over hours ago.
    final late = dinnerSlideWordsAt(DateTime(2026, 12, 23, 3, 19));
    expect(late.title, 'Late night');
    expect(late.subtitle.contains('tonight'), isFalse);
    // And no delivery promise either: at 03:25 every kitchen is shut.
    expect(late.subtitle.toLowerCase().contains('delivered'), isFalse);
    expect(late.subtitle.toLowerCase().contains('now'), isFalse);
    // Morning is about lunch, afternoon and evening about dinner.
    expect(dinnerSlideWordsAt(DateTime(2026, 12, 23, 9)).title, 'Lunch sorted');
    expect(dinnerSlideWordsAt(DateTime(2026, 12, 23, 14)).title, 'Dinner time');
    expect(dinnerSlideWordsAt(DateTime(2026, 12, 23, 20)).subtitle,
        'Burgers, sushi and salad for tonight');
  });
}
