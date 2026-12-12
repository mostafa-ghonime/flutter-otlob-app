import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/utils/currency.dart';

void main() {
  group('formatEgp', () {
    test('writes whole pounds without decimals', () {
      expect(formatEgp(180), 'EGP 180');
      expect(formatEgp(0), 'EGP 0');
    });

    test('keeps two decimals when the amount has them', () {
      expect(formatEgp(12.5), 'EGP 12.50');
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
}
