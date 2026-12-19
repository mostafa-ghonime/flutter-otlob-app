import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/core/day_part.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/state/home_suggestion.dart';

Order _order(String vendor, DateTime at) => Order(
  number: '1',
  placedAt: at,
  status: OrderStatus.delivered,
  itemCount: 1,
  deliveryType: 'Delivery',
  total: 100,
  photos: const <String>[],
  vendor: vendor,
);

void main() {
  // The same day at three different hours, which is the whole point of the
  // card: what it says is a fact about the part of the day, not the date.
  final morning = DateTime(2026, 12, 17, 7);
  final afternoon = DateTime(2026, 12, 17, 14);
  final evening = DateTime(2026, 12, 17, 21);

  test('no history means no card', () {
    expect(suggestionFrom(<Order>[], now: morning), isA<NoSuggestion>());
  });

  test('the same history reads three different ways at three hours', () {
    // Four mornings from Costa, two evenings from Cilantro, one lunchtime from
    // Starbucks: a real history has a shape per part of the day, and the card
    // has to show the shape of the part the reader is in.
    final history = <Order>[
      _order('Costa', DateTime(2026, 12, 17, 8)),
      _order('Costa', DateTime(2026, 12, 16, 7)),
      _order('Costa', DateTime(2026, 12, 15, 9)),
      _order('Costa', DateTime(2026, 12, 14, 8)),
      _order('Cilantro', DateTime(2026, 12, 16, 20)),
      _order('Cilantro', DateTime(2026, 12, 15, 21)),
      _order('Starbucks', DateTime(2026, 12, 14, 13)),
    ];

    final atMorning = suggestionFrom(history, now: morning);
    expect(atMorning, isA<DayPartHabit>());
    expect((atMorning as DayPartHabit).vendor, 'Costa');
    expect(atMorning.part, DayPart.morning);
    expect(atMorning.reason, '4 of your last 4 mornings');

    final atAfternoon = suggestionFrom(history, now: afternoon);
    expect(atAfternoon, isA<LastOrdered>());
    expect((atAfternoon as LastOrdered).vendor, 'Starbucks');

    final atEvening = suggestionFrom(history, now: evening);
    expect(atEvening, isA<LastOrdered>());
    expect((atEvening as LastOrdered).vendor, 'Cilantro');
  });

  test('a habit in one part of the day is not a habit in another', () {
    final history = <Order>[
      _order('Costa', DateTime(2026, 12, 17, 8)),
      _order('Costa', DateTime(2026, 12, 16, 8)),
      _order('Costa', DateTime(2026, 12, 15, 8)),
    ];
    expect(suggestionFrom(history, now: morning), isA<DayPartHabit>());
    // Same orders, read in the evening: nothing has been ordered in the
    // evening at all, so the card falls back to the last order rather than
    // claiming a morning habit as an evening one.
    final atEvening = suggestionFrom(history, now: evening);
    expect(atEvening, isA<LastOrdered>());
    expect((atEvening as LastOrdered).vendor, 'Costa');
  });

  test('two in a part is not a habit, and it falls back to the last order', () {
    final history = <Order>[
      _order('Costa', DateTime(2026, 12, 17, 8)),
      _order('Costa', DateTime(2026, 12, 16, 8)),
    ];
    final suggestion = suggestionFrom(history, now: morning);
    expect(suggestion, isA<LastOrdered>());
    expect((suggestion as LastOrdered).vendor, 'Costa');
  });

  test('the day parts are the three the spec names', () {
    // 05:00 to 11:59, 12:00 to 16:59, and 17:00 through to 04:59, so the small
    // hours stay in the evening they belong to.
    expect(dayPartFor(DateTime(2026, 12, 17, 4, 59)), DayPart.evening);
    expect(dayPartFor(DateTime(2026, 12, 17, 5)), DayPart.morning);
    expect(dayPartFor(DateTime(2026, 12, 17, 11, 59)), DayPart.morning);
    expect(dayPartFor(DateTime(2026, 12, 17, 12)), DayPart.afternoon);
    expect(dayPartFor(DateTime(2026, 12, 17, 16, 59)), DayPart.afternoon);
    expect(dayPartFor(DateTime(2026, 12, 17, 17)), DayPart.evening);
    expect(dayPartFor(DateTime(2026, 12, 17, 23, 59)), DayPart.evening);
  });
}
