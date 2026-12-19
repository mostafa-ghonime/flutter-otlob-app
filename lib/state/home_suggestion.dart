import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/day_part.dart';

/// What the home screen's opening card says, and why it says it.
///
/// The card is only allowed to make a claim the app can prove from the orders
/// it actually has. So there are two states and no third: a pattern the history
/// really shows, or the last thing he ordered. When there is no history at all
/// there is no card, because an empty suggestion is a guess dressed as a fact.
sealed class HomeSuggestion {
  const HomeSuggestion();
}

/// A dish he orders in the same part of the day often enough to notice.
///
/// The part is the one the app is in now, not the one the order was placed in
/// when the card was last read: at nine in the morning the card is about
/// mornings, and at nine at night it is about evenings.
class DayPartHabit extends HomeSuggestion {
  const DayPartHabit({
    required this.vendor,
    required this.part,
    required this.times,
    required this.of,
  });

  final String vendor;
  final DayPart part;

  /// How many of the last [of] orders in this part came from this vendor.
  final int times;
  final int of;

  /// The sentence the card shows, built from the counts rather than typed.
  String get reason => '$times of your last $of ${part.label}s';
}

/// Not enough history for a pattern: the last order is still a real fact.
class LastOrdered extends HomeSuggestion {
  const LastOrdered({required this.vendor, required this.placedAt});

  final String vendor;
  final DateTime placedAt;

  /// The date, not the vendor: the chip above already says whose order it was,
  /// and "Your last order" twice on one card is the card repeating itself.
  String get reason => 'Placed ${formatDate(placedAt)}';
}

/// Nothing to say yet.
class NoSuggestion extends HomeSuggestion {
  const NoSuggestion();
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

/// Reads the history and decides which state the card is in.
///
/// The ladder is deliberate and short, and every rung is a fact the orders
/// prove: a habit inside the part of the day the reader is in, then the last
/// order inside that part, then the last order at all, then no card. Nothing
/// is invented to fill the space, and the card never offers an evening dish
/// at breakfast because the habit is counted inside the part.
///
/// [of] is how many orders in this part the habit is counted against;
/// [minimumTimes] is how many of them have to be the same vendor before it is
/// a habit rather than a coincidence.
HomeSuggestion suggestionFrom(
  List<Order> history, {
  required DateTime now,
  int of = 5,
  int minimumTimes = 3,
}) {
  if (history.isEmpty) {
    return const NoSuggestion();
  }

  final part = dayPartFor(now);
  // Only orders placed in the same part of the day can be a morning habit.
  final samePart = history
      .where((order) => dayPartFor(order.placedAt) == part)
      .toList();

  if (samePart.length >= minimumTimes) {
    final counts = <String, int>{};
    for (final order in samePart) {
      counts[order.vendor] = (counts[order.vendor] ?? 0) + 1;
    }
    final leader = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    if (leader.value >= minimumTimes) {
      return DayPartHabit(
        vendor: leader.key,
        part: part,
        times: leader.value,
        of: samePart.length < of ? samePart.length : of,
      );
    }
  }

  // The last thing he ordered in this part of the day, if there is one.
  if (samePart.isNotEmpty) {
    final latest = samePart.reduce(
      (a, b) => a.placedAt.isAfter(b.placedAt) ? a : b,
    );
    return LastOrdered(vendor: latest.vendor, placedAt: latest.placedAt);
  }

  final latest = history.reduce(
    (a, b) => a.placedAt.isAfter(b.placedAt) ? a : b,
  );
  return LastOrdered(vendor: latest.vendor, placedAt: latest.placedAt);
}

/// The home card's state, read from the account's orders as they change.
///
/// It is a provider rather than a call inside the widget so the card cannot
/// invent its own history, and so a test can hand it a specific set of orders
/// and see the sentence that comes out.
final FutureProvider<HomeSuggestion> homeSuggestionProvider =
    FutureProvider<HomeSuggestion>((ref) async {
      final gateway = ref.watch(ordersProvider);
      final auth = ref.watch(authProvider);
      final uid = auth?.user?.uid;
      if (gateway == null || uid == null) {
        return const NoSuggestion();
      }
      final history = await gateway.watch(uid).first;
      return suggestionFrom(history, now: ref.watch(clockProvider)());
    });
