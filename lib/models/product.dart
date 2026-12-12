import 'option_group.dart';

/// A sellable item. [emoji] and [tint] stand in for the photography the design
/// uses; the app ships without image assets on purpose.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.description,
    required this.emoji,
    required this.tint,
    this.oldPrice,
    this.rating,
    this.optionGroups = const <OptionGroup>[],
  });

  final String id;
  final String name;
  final String brand;
  final String category;
  final num price;
  final String description;
  final String emoji;
  final int tint;
  final num? oldPrice;
  final double? rating;
  final List<OptionGroup> optionGroups;

  bool get isDiscounted => oldPrice != null && oldPrice! > price;
}
