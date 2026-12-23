/// Status shown on the order card pill.
///
/// One word per state, and every screen uses this word: the pill on the order
/// card, the chip on the tracking page and the headline above it. They used to
/// disagree, so the same order was "Processing" in the chip, "In the kitchen"
/// on the timeline and "On its way to you" in the headline, all at once.
enum OrderStatus {
  delivered('Delivered'),
  processing('In the kitchen'),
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
    required this.vendor,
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

  /// The store the order came from. One order, one store: the receipt says
  /// "From Costa" and it is true, and the one delivery fee paid for it.
  final String vendor;

  /// The same order carrying the number the shop gave it. The order is created
  /// the moment the person taps, and the number arrives with the write that
  /// saves it, so the rest of the order is built before its number exists.
  Order withNumber(String number) => Order(
    number: number,
    placedAt: placedAt,
    status: status,
    itemCount: itemCount,
    deliveryType: deliveryType,
    total: total,
    photos: photos,
    vendor: vendor,
  );
}
