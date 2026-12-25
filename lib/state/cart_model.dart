import 'package:flutter/foundation.dart';

import 'package:otlob_app/core/order_number.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/cart_line.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/models/saved_address.dart';
import 'package:otlob_app/motion/haptics.dart';

/// What an add did, so a screen can tell the person rather than swallow it.
enum AddOutcome {
  /// The line is in the cart.
  added,

  /// The cart already belongs to another store. One order comes from one
  /// store, so adding this one needs the person's decision first.
  otherVendor,
}

/// The single source of truth for what the customer is buying.
///
/// Home, the product page, the restaurant page and the cart screen all read
/// from this one model, so the bottom nav badge and the cart totals can never
/// drift apart.
class CartModel extends ChangeNotifier {
  CartModel();

  /// The fee for a store that has no restaurant page of its own.
  static const num deliveryFee = Catalog.standardDeliveryFee;

  final List<CartLine> _lines = <CartLine>[];
  final List<Order> _placedOrders = <Order>[];

  /// Orders placed in this session, newest first. The orders screen shows
  /// these above the two seeded orders from the design.
  List<Order> get placedOrders => List<Order>.unmodifiable(_placedOrders);

  List<CartLine> get lines => List<CartLine>.unmodifiable(_lines);

  bool get isEmpty => _lines.isEmpty;

  /// The store this cart belongs to: the brand of its first line.
  ///
  /// One order, one store, one delivery fee. That is what makes "From Costa"
  /// on the receipt a fact rather than a guess, and what makes the flat fee a
  /// promise the app can keep. A cart that mixed Starbucks, Costa and Cilantro
  /// could not say where the food comes from, and no single fee could pay for
  /// three deliveries.
  String? get vendor => _lines.isEmpty ? null : _lines.first.product.brand;

  /// Whether this product belongs in the current cart.
  bool holds(Product product) => vendor == null || vendor == product.brand;

  /// Units, not lines. The badge counts cups, the cart header counts lines.
  int get itemCount => _lines.fold<int>(0, (sum, line) => sum + line.quantity);

  int get lineCount => _lines.length;

  num get subtotal => _lines.fold<num>(0, (sum, line) => sum + line.lineTotal);

  /// Nothing, until the shop says what delivery costs.
  ///
  /// The shop sends its own methods and the person picks one at the checkout,
  /// so before that there is no delivery cost to add. This used to add the
  /// bundled fee - 25, a number no shop method charges - and every total in
  /// the app was built on it: the cart header, the bar, the summary. The fee
  /// is the shop's, and it arrives with the checkout.
  num get deliveryTotal => 0;

  /// What the cart's own lines come to. Not a grand total: the delivery cost
  /// is added at the checkout, by the shop.
  num get total => subtotal;

  AddOutcome add(
    Product product, {
    int quantity = 1,
    List<ProductOption> options = const <ProductOption>[],
    bool replaceVendor = false,
  }) {
    if (!holds(product)) {
      if (!replaceVendor) {
        return AddOutcome.otherVendor;
      }
      _lines.clear();
    }
    Haptics.added();
    final incoming = CartLine(
      product: product,
      quantity: quantity,
      options: options,
    );
    final index = _lines.indexWhere(
      (line) => line.signature == incoming.signature,
    );
    if (index == -1) {
      _lines.add(incoming);
    } else {
      _lines[index] = _lines[index].copyWith(
        quantity: _lines[index].quantity + quantity,
      );
    }
    notifyListeners();
    return AddOutcome.added;
  }

  void increment(CartLine line) {
    final index = _lines.indexOf(line);
    if (index == -1) {
      return;
    }
    _lines[index] = line.copyWith(quantity: line.quantity + 1);
    notifyListeners();
  }

  /// Drops the line when the quantity would go below one.
  void decrement(CartLine line) {
    final index = _lines.indexOf(line);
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

  /// Puts the cart back as the device left it.
  ///
  /// Only into an empty cart: a person who has already put something in during
  /// this session is not overruled by a read that finished late.
  void hydrate(List<CartLine> lines) {
    if (_lines.isNotEmpty || lines.isEmpty) {
      return;
    }
    _lines.addAll(lines);
    notifyListeners();
  }

  /// Puts a removed line back where it was, so undo returns the cart to the
  /// shape it had rather than to something like it.
  void restore(CartLine line, int index) {
    final at = index < 0 || index > _lines.length ? _lines.length : index;
    _lines.insert(at, line);
    notifyListeners();
  }

  void remove(CartLine line) {
    _lines.remove(line);
    notifyListeners();
  }

  /// Turns the cart into an order and empties it.
  ///
  /// [number] is the number the account's next order should carry. Without it,
  /// the session counts from 10246, which is right offline and wrong the moment
  /// a second session places an order.
  Order? placeOrder({String? number, SavedAddress? address}) {
    if (_lines.isEmpty) {
      return null;
    }
    final order = Order(
      number: number ?? OrderNumber.provisional(_placedOrders.length),
      placedAt: DateTime.now(),
      status: OrderStatus.placed,
      itemCount: itemCount,
      // Nothing offered a delivery speed, so the order carries none: the
      // receipt used to read "Delivery Express" for a choice nobody made.
      deliveryType: '',
      total: total,
      photos: _lines
          .map((line) => line.product.imageAsset)
          .whereType<String>()
          .toList(growable: false),
      // The receipt has to be able to say what was ordered and where it goes:
      // a count of items and no address is not a receipt.
      items: _lines
          .map(
            (line) => OrderItem(
              name: line.product.name,
              quantity: line.quantity,
              price: line.lineTotal,
            ),
          )
          .toList(growable: false),
      address: address,
      deliveryFee: deliveryTotal,
      vendor: vendor ?? 'OTLOB',
    );
    _placedOrders.insert(0, order);
    _lines.clear();
    notifyListeners();
    return order;
  }

  /// Puts the shop's number on the order this session is holding.
  ///
  /// The order exists before the shop answers, carrying a number for a device
  /// that has no account. When the shop answers with the real one, both copies
  /// have to carry it: the orders screen merges the session's orders with the
  /// account's by number, so two numbers would draw one order twice.
  Order? renumber(Order order, String number) {
    final index = _placedOrders.indexOf(order);
    if (index < 0) {
      return null;
    }
    final updated = order.withNumber(number);
    _placedOrders[index] = updated;
    notifyListeners();
    return updated;
  }

  /// Puts a set of lines back as they were, in their order.
  ///
  /// Used when a checkout could not be confirmed: the order never happened, so
  /// the cart has to come back exactly as the person left it, ready to try
  /// again, rather than a receipt for food that was never ordered.
  void restoreAll(List<CartLine> lines) {
    _lines
      ..clear()
      ..addAll(lines);
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
