import 'package:otlob_app/models/restaurant.dart';

/// One trading day, in minutes from midnight. A [close] past 1440 means the
/// kitchen trades into the next morning.
class TradingDay {
  const TradingDay(this.open, this.close);

  final int open;
  final int close;
}

/// A kitchen's week: one [TradingDay] per weekday, keyed the way
/// [DateTime.weekday] counts (1 = Monday). A missing day is a day off.
class OpeningHours {
  const OpeningHours(this.days);

  final Map<int, TradingDay> days;
}

/// Whether the kitchen is taking orders at a moment, and the words its badge
/// reads.
class OpeningStatus {
  const OpeningStatus({required this.isOpen, required this.label});

  final bool isOpen;
  final String label;
}

/// What the kitchen's badge says at [now].
///
/// The badge is the one place a reader is told whether they can order, so it
/// is worked out from the week the restaurant carries. A sentence written into
/// the catalogue is true the day it is written and wrong every night after it.
OpeningStatus openingStatusAt(Restaurant restaurant, DateTime now) {
  final week = restaurant.openingHours.days;
  final minutes = now.hour * 60 + now.minute;

  // The window that started yesterday and has not closed yet: a kitchen open
  // 11:00 to 03:00 is still open at half past two in the morning.
  final yesterday = week[((now.weekday + 5) % 7) + 1];
  if (yesterday != null && yesterday.close > 1440 && minutes < yesterday.close - 1440) {
    return OpeningStatus(
      isOpen: true,
      label: 'Open until ${_clock(yesterday.close % 1440)}',
    );
  }

  final today = week[now.weekday];
  if (today != null && minutes >= today.open && minutes < today.close) {
    return OpeningStatus(
      isOpen: true,
      label: 'Open until ${_clock(today.close % 1440)}',
    );
  }

  return OpeningStatus(
    isOpen: false,
    label: 'Closed \u00b7 opens ${_nextOpening(week, now.weekday, minutes)}',
  );
}

/// The next time the kitchen opens, as the badge reads it: a bare clock when
/// it opens later today, and the weekday in front of it on any other day.
String _nextOpening(Map<int, TradingDay> week, int weekday, int minutes) {
  for (var step = 0; step < 8; step++) {
    final day = ((weekday - 1 + step) % 7) + 1;
    final hours = week[day];
    if (hours == null) continue;
    if (step == 0 && minutes >= hours.open) continue;
    final clock = _clock(hours.open % 1440);
    return step == 0 ? clock : '${_weekdayName(day)} $clock';
  }
  return 'soon';
}

/// Minutes from midnight as the badge writes them. Midnight is a word, not
/// "12:00 AM": the badge already reads "Open until 3:00 AM" beside it, and a
/// closing time that is the end of the day reads better named.
String _clock(int minutes) {
  final hour = (minutes ~/ 60) % 24;
  final minute = minutes % 60;
  if (hour == 0 && minute == 0) return 'midnight';
  final suffix = hour < 12 ? 'AM' : 'PM';
  final twelve = hour % 12 == 0 ? 12 : hour % 12;
  return '$twelve:${minute.toString().padLeft(2, '0')} $suffix';
}

String _weekdayName(int weekday) => const <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][weekday - 1];
