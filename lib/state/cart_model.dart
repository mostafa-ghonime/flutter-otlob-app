import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../models/cart_line.dart';
import '../models/option_group.dart';
import '../models/order.dart';
import '../models/product.dart';

/// The single source of truth for what the customer is buying.
///
/// Home, the product page, the restaurant page and the cart screen all read
/// from this one model, so the bottom nav badge and the cart totals can never
/// drift apart.
class CartModel extends ChangeNotifier {
  CartModel({bool seeded = true}) {
    if (seeded) {
      _seedFromDesign();
    }
  }

  static const num deliveryFee = 25;

  final List<CartLine> _lines = <CartLine>[];
  final List<Order> _placedOrders = <Order>[];

  /// Orders placed in this session, newest first. The orders screen shows
  /// these above the two seeded orders from the design.
  List<Order> get placedOrders => List<Order>.unmodifiable(_placedOrders);

  List<CartLine> get lines => List<CartLine>.unmodifiable(_lines);

  /// Two lines, three units: the numbers drawn in the design.
  void _seedFromDesign() {
    _lines
      ..add(CartLine(product: Catalog.productById('double-caramel-frappuccino'), quantity: 2))
      ..add(CartLine(product: Catalog.productById('on-the-run-macchiato'), quantity: 2));
  }

  bool get isEmpty => _lines.isEmpty;

  /// Units, not lines. The badge counts cups, the cart header counts lines.
  int get itemCount => _lines.fold<int>(0, (int sum, CartLine line) => sum + line.quantity);

  int get lineCount => _lines.length;

  num get subtotal => _lines.fold<num>(0, (num sum, CartLine line) => sum + line.lineTotal);

  num get deliveryTotal => isEmpty ? 0 : deliveryFee;

  num get total => subtotal + deliveryTotal;

  void add(
    Product product, {
    int quantity = 1,
    List<ProductOption> options = const <ProductOption>[],
  }) {
    final CartLine incoming = CartLine(
      product: product,
      quantity: quantity,
      options: options,
    );
    final int index = _lines.indexWhere((CartLine line) => line.signature == incoming.signature);
    if (index == -1) {
      _lines.add(incoming);
    } else {
      _lines[index] = _lines[index].copyWith(quantity: _lines[index].quantity + quantity);
    }
    notifyListeners();
  }

  void increment(CartLine line) {
    final int index = _lines.indexOf(line);
    if (index == -1) {
      return;
    }
    _lines[index] = line.copyWith(quantity: line.quantity + 1);
    notifyListeners();
  }

  /// Drops the line when the quantity would go below one.
  void decrement(CartLine line) {
    final int index = _lines.indexOf(line);
    if (index == -1) {
      return;
    }
    if (line.quantity <= 1) {
      _lines.removeAt(index);
    } else {
      _lines[index] = line.copyWith(quantity: line.quantity - 1);
    }
    notifyListeners();
  }

  void remove(CartLine line) {
    _lines.remove(line);
    notifyListeners();
  }

  /// Turns the cart into an order and empties it.
  Order? placeOrder() {
    if (_lines.isEmpty) {
      return null;
    }
    final Order order = Order(
      number: '#${10246 + _placedOrders.length}',
      placedAt: DateTime.now(),
      status: OrderStatus.processing,
      itemCount: itemCount,
      deliveryType: 'Express',
      total: total,
      photos: _lines
          .map((CartLine line) => line.product.imageAsset)
          .whereType<String>()
          .toList(growable: false),
    );
    _placedOrders.insert(0, order);
    _lines.clear();
    notifyListeners();
    return order;
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
