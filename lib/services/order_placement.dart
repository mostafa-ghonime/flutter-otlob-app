/// How an order gets its number, and what happens when the shop cannot give it
/// one.
///
/// Two paths, one order. The shop's counter is the real one: it issues the
/// number inside the write that saves the order, so two accounts, two devices
/// and two tabs cannot come away with the same number.
///
/// The counter needs one Firestore rule to exist. Until that rule is published
/// - and whenever the device is offline, or the transaction cannot be held -
/// the counter is refused, and a sale is never lost to a numbering problem. The
/// order is then written the way it was before the counter existed: numbered
/// from the account's own orders. That is the defect this replaces, kept on
/// purpose as the fallback, and it is the reason the rule has to be published
/// before numbering is unique.
///
/// The branch is here, in one place, rather than inside the write: this is the
/// policy, and it is the piece that can be tested on both sides without a
/// database.
class OrderPlacement {
  const OrderPlacement();

  /// The number the order was written with.
  ///
  /// [fromTheShop] writes the order and returns the number the counter issued.
  /// [fromTheAccount] writes it and returns a number counted from this
  /// account's own orders. Whichever runs, the order is written exactly once:
  /// the two are not tried in sequence, they are two ways of doing one write.
  Future<String> place({
    required Future<String> Function() fromTheShop,
    required Future<String> Function() fromTheAccount,
  }) async {
    try {
      return await fromTheShop();
    } on Object catch (_) {
      return await fromTheAccount();
    }
  }
}
