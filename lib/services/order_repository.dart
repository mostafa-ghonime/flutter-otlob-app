import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../models/order.dart';

/// Orders, as documents: one collection per account, under `users/{uid}`.
///
/// Screens hand this an [Order] and get [Order]s back. The Firestore types
/// stay in this file.
class OrderRepository {
  OrderRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _orders(String uid) =>
      _db.collection('users').doc(uid).collection('orders');

  /// Writes the order under an id Firestore picks.
  ///
  /// The id is not the order's number: two sessions both count from 10246, so
  /// a number used as the id made the second order overwrite the first.
  Future<void> save(String uid, Order order) {
    return _orders(uid).doc().set(<String, dynamic>{
      'number': order.number,
      'placedAt': Timestamp.fromDate(order.placedAt),
      'status': order.status.name,
      'itemCount': order.itemCount,
      'deliveryType': order.deliveryType,
      'total': order.total,
      'photos': order.photos,
    });
  }

  /// The number the next order should carry: one past the highest already on
  /// the account, so two orders never share a number.
  Future<int> nextNumber(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _orders(uid).get();
    int highest = 10245;
    for (final QueryDocumentSnapshot<Map<String, dynamic>> document in snapshot.docs) {
      final String stored = (document.data()['number'] as String? ?? '').replaceAll('#', '');
      final int parsed = int.tryParse(stored) ?? 0;
      if (parsed > highest) {
        highest = parsed;
      }
    }
    return highest + 1;
  }

  Stream<List<Order>> watch(String uid) {
    return _orders(uid).orderBy('placedAt', descending: true).limit(20).snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => _fromDoc(doc))
              .toList(growable: false),
        );
  }

  static Order _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data();
    final Object? placed = data['placedAt'];
    return Order(
      number: (data['number'] as String?) ?? doc.id,
      placedAt: placed is Timestamp ? placed.toDate() : DateTime.now(),
      status: OrderStatus.values.firstWhere(
        (OrderStatus status) => status.name == data['status'],
        orElse: () => OrderStatus.processing,
      ),
      itemCount: (data['itemCount'] as num?)?.toInt() ?? 0,
      deliveryType: (data['deliveryType'] as String?) ?? 'Express',
      total: (data['total'] as num?) ?? 0,
      photos: (data['photos'] as List<dynamic>?)?.cast<String>() ?? const <String>[],
    );
  }
}
