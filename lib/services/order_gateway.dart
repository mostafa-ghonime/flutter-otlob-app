import 'package:otlob_app/models/order.dart';

/// What the app asks of the order store, and nothing about Firestore.
///
/// The same shape as the session gateway and for the same reason: checkout is
/// the last step of the path a person walks, and while the only implementation
/// needed a Firestore instance the last step could not be tested at all. With
/// this, a test can place an order, refuse one, or make one take its time.
abstract interface class OrderGateway {
  /// Writes the order on the account it belongs to.
  Future<void> save(String uid, Order order);

  /// The number the next order should carry on this account.
  Future<int> nextNumber(String uid);

  /// The account's orders as they change, so the orders screen follows the
  /// store rather than a copy taken once.
  Stream<List<Order>> watch(String uid);
}
