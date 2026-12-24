import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import 'package:otlob_app/core/order_number.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/saved_address.dart';
import 'package:otlob_app/services/order_gateway.dart';
import 'package:otlob_app/services/order_placement.dart';

/// Orders, as documents: one collection per account, under `users/{uid}`.
///
/// Screens hand this an [Order] and get [Order]s back. The Firestore types
/// stay in this file.
class OrderRepository implements OrderGateway {
  OrderRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _orders(String uid) =>
      _db.collection('users').doc(uid).collection('orders');

  /// The shop's counter: one document, every account reading and moving it.
  ///
  /// It lives outside the accounts on purpose. A counter per account is what
  /// the numbers used to come from, and it gave every account the same first
  /// number, because each account counted its own orders from zero.
  static const String _counterCollection = 'shop';
  static const String _counterDocument = 'counters';
  static const String _counterField = 'orderNumber';

  DocumentReference<Map<String, dynamic>> get _counter =>
      _db.collection(_counterCollection).doc(_counterDocument);

  /// The number policy: the shop's counter when it answers, this account's own
  /// count when it does not. One branch, in [OrderPlacement].
  static const OrderPlacement _placement = OrderPlacement();

  /// Writes the order and returns the number it was written with.
  @override
  Future<String> place(String uid, Order order) {
    return _placement.place(
      fromTheShop: () => _placeFromTheShop(uid, order),
      fromTheAccount: () => _placeFromTheAccount(uid, order),
    );
  }

  /// The shop's counter: the read of it, the move of it and the write of the
  /// order are one transaction, so Firestore either commits all three or none.
  /// Two accounts ordering at the same moment get two numbers, and so do two
  /// devices on one account.
  Future<String> _placeFromTheShop(String uid, Order order) {
    final document = _orders(uid).doc();
    return _db.runTransaction<String>((transaction) async {
      final snapshot = await transaction.get(_counter);
      final last =
          (snapshot.data()?[_counterField] as num?)?.toInt() ??
          OrderNumber.lastBeforeTheCounter;
      final issued = last + 1;
      final number = OrderNumber.issued(issued);
      transaction
        ..set(_counter, <String, dynamic>{_counterField: issued})
        ..set(document, _fields(order, number));
      return number;
    });
  }

  /// The fallback: the number is counted from this account's own orders, one
  /// past the highest, which is how every account's first order came to be
  /// #10246. It writes the order all the same.
  Future<String> _placeFromTheAccount(String uid, Order order) async {
    final snapshot = await _orders(uid).get();
    final number = OrderNumber.afterExisting(
      snapshot.docs.map(
        (document) => document.data()['number'] as String? ?? '',
      ),
    );
    await _orders(uid).doc().set(_fields(order, number));
    return number;
  }

  static Map<String, dynamic> _fields(Order order, String number) =>
      <String, dynamic>{
        'number': number,
        'placedAt': Timestamp.fromDate(order.placedAt),
        'status': order.status.name,
        'itemCount': order.itemCount,
        'deliveryType': order.deliveryType,
        'total': order.total,
        'vendor': order.vendor,
        'deliveryFee': order.deliveryFee,
        'photos': order.photos,
        'items': order.items
            .map((item) => item.toMap())
            .toList(growable: false),
        if (order.address != null) 'address': order.address!.toMap(),
      };

  @override
  Stream<List<Order>> watch(String uid) {
    return _orders(uid)
        .orderBy('placedAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList(growable: false));
  }

  static Order _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final Object? placed = data['placedAt'];
    return Order(
      number: (data['number'] as String?) ?? doc.id,
      placedAt: placed is Timestamp ? placed.toDate() : DateTime.now(),
      status: OrderStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => OrderStatus.placed,
      ),
      itemCount: (data['itemCount'] as num?)?.toInt() ?? 0,
      deliveryType: (data['deliveryType'] as String?) ?? '',
      vendor: (data['vendor'] as String?) ?? 'OTLOB',
      total: (data['total'] as num?) ?? 0,
      deliveryFee: (data['deliveryFee'] as num?) ?? 0,
      photos:
          (data['photos'] as List<dynamic>?)?.cast<String>() ??
          const <String>[],
      items:
          (data['items'] as List<dynamic>?)
              ?.whereType<Map<dynamic, dynamic>>()
              .map((item) => OrderItem.fromMap(item.cast<String, dynamic>()))
              .toList(growable: false) ??
          const <OrderItem>[],
      address: data['address'] is Map<dynamic, dynamic>
          ? SavedAddress.fromMap(
              (data['address']! as Map<dynamic, dynamic>).cast<String, dynamic>(),
            )
          : null,
    );
  }
}
