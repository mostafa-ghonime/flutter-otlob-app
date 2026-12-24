/// One line in the server's basket.
class BasketLine {
  const BasketLine({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    this.pictureUrl,
    this.category,
    this.brand,
  });

  final int productId;
  final String name;
  final double price;
  final int quantity;
  final String? pictureUrl;
  final String? category;
  final String? brand;

  double get lineTotal => price * quantity;

  static BasketLine? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! num) return null;
    final price = json['price'];
    final quantity = json['quantity'];
    return BasketLine(
      productId: id.toInt(),
      name: json['productName'] is String ? json['productName']! as String : '',
      price: price is num ? price.toDouble() : 0,
      quantity: quantity is num ? quantity.toInt() : 0,
      pictureUrl: json['pictureUrl'] is String ? json['pictureUrl']! as String : null,
      category: json['category'] is String ? json['category']! as String : null,
      brand: json['brand'] is String ? json['brand']! as String : null,
    );
  }
}

/// The basket as the server holds it.
///
/// An empty basket is not a success the API can express: GET answers 500 when
/// there is nothing in it, so an empty basket is the caller's reading of that
/// status rather than a state the API reports.
class CustomerBasket {
  const CustomerBasket({required this.id, required this.lines});

  final String id;
  final List<BasketLine> lines;

  static const CustomerBasket empty = CustomerBasket(id: '', lines: <BasketLine>[]);

  double get subtotal => lines.fold<double>(0, (sum, line) => sum + line.lineTotal);
  int get itemCount => lines.fold<int>(0, (sum, line) => sum + line.quantity);

  static CustomerBasket? fromJson(Object? json) {
    if (json is! Map) return null;
    final raw = json['items'];
    final lines = <BasketLine>[];
    if (raw is List) {
      for (final entry in raw) {
        final line = BasketLine.fromJson(entry);
        if (line != null) lines.add(line);
      }
    }
    return CustomerBasket(
      id: json['id'] is String ? json['id']! as String : '',
      lines: lines,
    );
  }
}
