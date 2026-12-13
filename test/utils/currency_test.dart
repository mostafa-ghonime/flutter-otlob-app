import 'package:flutter_test/flutter_test.dart';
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
    });
  });

  test('formatReviews prints the way the frames write a count', () {
    expect(formatReviews(340), '340');
    expect(formatReviews(500), '500+');
    expect(formatReviews(1240), '1.2k');
  });
}
