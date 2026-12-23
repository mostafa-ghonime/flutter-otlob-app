import 'dart:async';

import 'package:otlob_app/core/order_number.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/services/order_gateway.dart';

/// An order store the test drives: it can accept an order, refuse one, or take
/// its time, and it keeps what it was given so a test can assert on it.
///
/// Its counter belongs to the store, not to the account, because the real one
/// does: the same instance hands account A and account B different numbers, and
/// a test that signs in twice is measuring the thing that was broken.
class FakeOrders implements OrderGateway {
  FakeOrders({this.failSave = false, int? counter})
    : _counter = counter ?? OrderNumber.lastBeforeTheCounter;

  bool failSave;
  int _counter;
  final List<Order> saved = <Order>[];

  @override
  Future<String> place(String uid, Order order) async {
    if (failSave) throw StateError('the store refused the order');
    _counter += 1;
    final number = OrderNumber.issued(_counter);
    saved.insert(0, order.withNumber(number));
    return number;
  }

  @override
  Stream<List<Order>> watch(String uid) => Stream<List<Order>>.value(saved);
}
