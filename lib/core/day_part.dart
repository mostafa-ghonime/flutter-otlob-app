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
/// What the header says to somebody opening the app at [now].
///
/// The small hours keep the evening's section - an order placed at one in the
/// morning is still tonight - but not its greeting: nobody opening the app at
/// half past one wants to be told good evening, and "good morning" is a lie
/// about a morning they have not reached.
String greetingAt(DateTime now) {
  if (now.hour < 5) return 'Hello';
  return dayPartFor(now).greeting;
}

DayPart dayPartFor(DateTime now) {
  final hour = now.hour;
  if (hour >= 5 && hour < 12) return DayPart.morning;
  if (hour >= 12 && hour < 17) return DayPart.afternoon;
  return DayPart.evening;
}

/// The words the home banner's dinner slide carries at [now].
///
/// The banner is the first thing on the screen, and its third slide is the only
/// copy in the app that names a meal. Written as a constant it read "Dinner
/// time - for tonight" at twenty past three in the morning, when dinner was
/// over hours ago; so it reads the same clock the greeting reads, and the small
/// hours get words that are true at that hour instead of a second helper or a
/// second map.
({String title, String subtitle}) dinnerSlideWordsAt(DateTime now) {
  if (now.hour < 5) {
    // No delivery claim at this hour: the app's own opening hours have every
    // kitchen in the catalogue shut between three and six in the morning, so a
    // banner promising delivery now would contradict the page one tap away.
    return (
      title: 'Late night',
      subtitle: 'Burgers, sushi and salad, on the menu',
    );
  }
  if (dayPartFor(now) == DayPart.morning) {
    return (
      title: 'Lunch sorted',
      subtitle: 'Burgers, sushi and salad for later today',
    );
  }
  return (
    title: 'Dinner time',
    subtitle: 'Burgers, sushi and salad for tonight',
  );
}

/// The part of the day as a heading reads it, asked with the clock.
///
/// The enum's own word is right for seventeen to midnight and wrong after it:
/// at half past three the evening section still calls itself "tonight", which
/// points at a dinner that has not happened yet. So a heading asks here, and
/// the small hours say "right now" - true at any hour, and true of a grid that
/// is the same grid all night.
String sectionAt(DateTime now) {
  if (now.hour < 5) return 'right now';
  return dayPartFor(now).section;
}

/// The same for the noun a phrase is built on: "your evening order" is a habit
/// counted inside evenings, and at half past three that order was a late-night
/// one.
String labelAt(DateTime now) {
  if (now.hour < 5) return 'late-night';
  return dayPartFor(now).label;
}
