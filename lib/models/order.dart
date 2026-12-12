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
    required this.photos,
  });

  final String number;
  final DateTime placedAt;
  final OrderStatus status;
  final int itemCount;
  final String deliveryType;
  final num total;
  /// The design's photographs of the items in the order, in the order the
  /// frame draws them.
  final List<String> photos;
}
