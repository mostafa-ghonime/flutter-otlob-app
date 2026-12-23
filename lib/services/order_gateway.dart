import 'package:otlob_app/models/order.dart';

/// What the app asks of the order store, and nothing about Firestore.
///
/// The same shape as the session gateway and for the same reason: checkout is
/// the last step of the path a person walks, and while the only implementation
/// needed a Firestore instance the last step could not be tested at all. With
/// this, a test can place an order, refuse one, or make one take its time.
abstract interface class OrderGateway {
  /// Writes the order on the account it belongs to and returns the number it
  /// was written with.
  ///
  /// One call, because the number is issued by the write itself: asking for a
  /// number and then writing the order is two steps, and two orders can be
  /// between them. The number belongs to the shop, not to the account - and
  /// where the shop's counter cannot be reached, the store still writes the
  /// order and counts the number per account, so a sale is never lost to a
  /// numbering problem. [OrderPlacement] is that branch.
  Future<String> place(String uid, Order order);

  /// The account's orders as they change, so the orders screen follows the
  /// store rather than a copy taken once.
  Stream<List<Order>> watch(String uid);
}
