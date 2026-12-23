/// Order numbers, and the one place that knows what one looks like.
///
/// A number belongs to the shop, not to the account. It is issued by the write
/// that creates the order, out of a counter every account shares, so two
/// accounts, two devices and two tabs never come away with the same number. It
/// used to be counted per account from that account's own orders, which handed
/// the first order of every account the same number.
abstract final class OrderNumber {
  /// The highest number that existed before the shop had a counter: the
  /// design's seeded order and the orders written while the count was per
  /// account. The counter starts above it, so nothing already written is
  /// renumbered.
  static const int lastBeforeTheCounter = 10246;

  /// The shop's number, as a person reads it.
  static String issued(int value) => '#$value';

  /// The number an order carries when there was no shop to ask: signed out, or
  /// offline. That order lives on this device only, and the screen that shows
  /// it says so.
  static String provisional(int placedThisSession) =>
      issued(lastBeforeTheCounter + placedThisSession + 1);

  /// One past the highest number this account already holds.
  ///
  /// This is the fallback's arithmetic, used when the shop's counter cannot be
  /// reached: it counts each account from zero, which is why the first order of
  /// every account used to be #10246. It is kept so a refused counter never
  /// costs a sale, not because it is right.
  static String afterExisting(Iterable<String> stored) {
    var highest = lastBeforeTheCounter;
    for (final number in stored) {
      final parsed = int.tryParse(number.replaceAll('#', '')) ?? 0;
      if (parsed > highest) {
        highest = parsed;
      }
    }
    return issued(highest + 1);
  }
}
