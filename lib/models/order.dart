import 'package:otlob_app/models/saved_address.dart';

/// Status shown on the order card pill.
///
/// One word per state, and every screen uses this word: the pill on the order
/// card, the chip on the tracking page and the headline above it. They used to
/// disagree, so the same order was "Processing" in the chip, "In the kitchen"
/// on the timeline and "On its way to you" in the headline, all at once.
enum OrderStatus {
  /// The order exists and nothing has happened to it yet. A new order is born
  /// here: it used to be born "In the kitchen", which claimed the kitchen had
  /// accepted work it had not been given.
  placed('Placed'),
  delivered('Delivered'),
  processing('In the kitchen'),
  cancelled('Cancelled');

  const OrderStatus(this.label);

  final String label;
}

/// One line of an order, as it was when the order was placed.
///
/// A snapshot, not a link: the menu can change price tomorrow and this order
/// still has to say what it cost. The order used to carry only a count, so
/// the receipt could say "Items 1" and never say what the one item was.
class OrderItem {
  const OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromMap(Map<String, dynamic> data) => OrderItem(
    name: (data['name'] as String?) ?? '',
    quantity: (data['quantity'] as num?)?.toInt() ?? 0,
    price: (data['price'] as num?) ?? 0,
  );

  final String name;
  final int quantity;
  final num price;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'name': name,
    'quantity': quantity,
    'price': price,
  };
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
    this.items = const <OrderItem>[],
    this.address,
    this.deliveryFee = 0,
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

  /// What was ordered, line by line.
  final List<OrderItem> items;

  /// The order in one line: the first dish by name, and how many more there
  /// were. A card that says "1 item" makes the person open the order to find
  /// out what they bought.
  String get dishesLine {
    if (items.isEmpty) {
      return '$itemCount ${itemCount == 1 ? 'item' : 'items'}';
    }
    final first = items.first;
    final head = first.quantity > 1
        ? '${first.name} \u00d7 ${first.quantity}'
        : first.name;
    final more = items.length - 1;
    return more > 0 ? '$head +$more' : head;
  }

  /// Where it goes, as it stood when the order was placed.
  final SavedAddress? address;

  /// What the delivery cost, itemised on the receipt. It is money the customer
  /// is charged, so it is a line of its own: removing the invented "Express"
  /// delivery *speed* took the fee off the receipt with it, and the lines then
  /// did not add up to the total.
  final num deliveryFee;

  /// The store the order came from. One order, one store: the receipt says
  /// "From Costa" and it is true, and the one delivery fee paid for it.
  final String vendor;

  /// The same order carrying the number the shop gave it. The order is created
  /// the moment the person taps, and the number arrives with the write that
  /// saves it, so the rest of the order is built before its number exists.
  /// The same order under the number the shop issued.
  ///
  /// Every field has to come across. This rebuilt the order from a short list
  /// of fields, so the number arrived and the lines, the address and the
  /// delivery fee did not: the receipt then showed a total that its own lines
  /// could not reach.
  Order withNumber(String number) => Order(
    number: number,
    placedAt: placedAt,
    status: status,
    itemCount: itemCount,
    deliveryType: deliveryType,
    total: total,
    photos: photos,
    vendor: vendor,
    items: items,
    address: address,
    deliveryFee: deliveryFee,
  );
}
