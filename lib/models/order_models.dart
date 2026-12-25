import 'package:otlob_app/models/account_models.dart';

/// A way the shop can deliver, with the cost it charges.
class DeliveryMethod {
  const DeliveryMethod({
    required this.id,
    required this.shortName,
    required this.description,
    required this.cost,
    required this.deliveryTime,
  });

  final int id;
  final String shortName;
  final String description;
  final double cost;
  final String deliveryTime;

  static DeliveryMethod? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! num) return null;
    final cost = json['cost'];
    return DeliveryMethod(
      id: id.toInt(),
      shortName: json['shortName'] is String ? json['shortName']! as String : '',
      description: json['description'] is String ? json['description']! as String : '',
      cost: cost is num ? cost.toDouble() : 0,
      deliveryTime: json['deliveryTime'] is String ? json['deliveryTime']! as String : '',
    );
  }
}

/// One line of a placed order.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    this.pictureUrl,
  });

  final int productId;
  final String name;
  final double price;
  final int quantity;
  final String? pictureUrl;

  static OrderLine? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['productId'];
    return OrderLine(
      productId: id is num ? id.toInt() : 0,
      name: json['productName'] is String ? json['productName']! as String : '',
      price: json['price'] is num ? (json['price']! as num).toDouble() : 0,
      quantity: json['quantity'] is num ? (json['quantity']! as num).toInt() : 0,
      pictureUrl: json['pictureUrl'] is String ? json['pictureUrl']! as String : null,
    );
  }
}

/// An order the API has accepted.
///
/// It carries what the shop's own order record carries: the status, the date,
/// the shipping address, the delivery method and its cost, the subtotal, the
/// total and the lines with their pictures. Nothing here is computed.
class PlacedOrder {
  const PlacedOrder({
    required this.id,
    required this.buyerEmail,
    required this.status,
    required this.placedAt,
    required this.lines,
    required this.total,
    this.subTotal,
    this.deliveryMethod,
    this.deliveryCost,
    this.address,
  });

  final int id;
  final String buyerEmail;
  final String status;
  final DateTime? placedAt;
  final List<OrderLine> lines;
  final double total;

  /// The shop's own breakdown. Null when the record does not carry it, and
  /// then the screen does not draw the row: a subtotal the app worked out is
  /// not the shop's subtotal.
  final double? subTotal;
  final String? deliveryMethod;
  final double? deliveryCost;
  final PostalAddress? address;

  static PlacedOrder? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! num) return null;
    final raw = json['items'];
    final lines = <OrderLine>[];
    if (raw is List) {
      for (final entry in raw) {
        final line = OrderLine.fromJson(entry);
        if (line != null) lines.add(line);
      }
    }
    final total = json['total'];
    return PlacedOrder(
      id: id.toInt(),
      buyerEmail: json['buyerEmail'] is String ? json['buyerEmail']! as String : '',
      status: json['status'] is String ? json['status']! as String : '',
      // The shop sends an instant with an offset (…+00:00). It is converted to
      // the device's own zone here, once, so every screen prints the time the
      // person placed the order rather than the shop's clock.
      placedAt: json['orderDate'] is String
          ? DateTime.tryParse(json['orderDate']! as String)?.toLocal()
          : null,
      lines: lines,
      total: total is num ? total.toDouble() : 0,
      subTotal: json['subTotal'] is num
          ? (json['subTotal']! as num).toDouble()
          : null,
      deliveryMethod: json['deliveryMethod'] is String &&
              (json['deliveryMethod']! as String).trim().isNotEmpty
          ? (json['deliveryMethod']! as String).trim()
          : null,
      deliveryCost: json['deliveryCost'] is num
          ? (json['deliveryCost']! as num).toDouble()
          : null,
      address: PostalAddress.fromJson(json['shippingAddress']),
    );
  }
}
