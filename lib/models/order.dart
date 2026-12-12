import 'package:flutter/widgets.dart';

/// Status shown on the order card pill.
enum OrderStatus {
  delivered('Delivered'),
  processing('Processing'),
  cancelled('Cancelled');

  const OrderStatus(this.label);

  final String label;
}

class Order {
  const Order({
    required this.number,
    required this.placedAt,
    required this.status,
    required this.itemCount,
    required this.deliveryType,
    required this.total,
    required this.icons,
  });

  final String number;
  final DateTime placedAt;
  final OrderStatus status;
  final int itemCount;
  final String deliveryType;
  final num total;
  final List<IconData> icons;
}
