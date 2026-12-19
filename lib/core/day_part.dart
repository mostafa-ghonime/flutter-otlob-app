/// The parts of a day the app is allowed to know about, and the one place it
/// decides which one it is.
///
/// The home screen changes with the clock: the greeting, the opening card and
/// the heading over the grid all read from here. They read from here rather
/// than each working it out, because a screen that greets a reader good
/// morning while the card above it offers their evening order is worse than
/// either state on its own. Nothing outside this file compares an hour to a
/// number, and test/architecture_test.dart fails the build if something does.
enum DayPart {
  /// 05:00 to 11:59.
  morning('morning', 'this morning', 'Good morning'),

  /// 12:00 to 16:59.
  afternoon('afternoon', 'this afternoon', 'Good afternoon'),

  /// 17:00 to 04:59. The small hours belong to the evening before, not to a
  /// morning nobody has started yet.
  evening('evening', 'tonight', 'Good evening');

  const DayPart(this.label, this.section, this.greeting);

  /// The word for the part itself: "morning".
  final String label;

  /// The same part as a heading reads it: "this morning", "tonight".
  final String section;

  /// What the header says to somebody opening the app in this part.
  final String greeting;
}

/// The part of the day [now] falls in.
///
/// Morning is 05:00 to 11:59, afternoon 12:00 to 16:59, and evening from
/// 17:00 through to 04:59, so a reader at two in the morning is still in the
/// evening they were in an hour ago rather than in a morning that has not
/// begun.
DayPart dayPartFor(DateTime now) {
  final hour = now.hour;
  if (hour >= 5 && hour < 12) return DayPart.morning;
  if (hour >= 12 && hour < 17) return DayPart.afternoon;
  return DayPart.evening;
}
