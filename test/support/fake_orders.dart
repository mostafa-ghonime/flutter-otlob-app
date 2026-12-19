import 'dart:async';

import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/services/order_gateway.dart';

/// An order store the test drives: it can accept an order, refuse one, or take
/// its time, and it keeps what it was given so a test can assert on it.
class FakeOrders implements OrderGateway {
  FakeOrders({this.failSave = false, this.next = 10247});

  bool failSave;
  int next;
  final List<Order> saved = <Order>[];

  @override
  Future<void> save(String uid, Order order) async {
    if (failSave) throw StateError('the store refused the order');
    saved.add(order);
  }

  @override
  Future<int> nextNumber(String uid) async => next;

  @override
  Stream<List<Order>> watch(String uid) => Stream<List<Order>>.value(saved);
}
