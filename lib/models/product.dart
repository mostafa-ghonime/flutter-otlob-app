import 'package:flutter/widgets.dart';

import 'package:otlob_app/models/option_group.dart';

/// A sellable item. [imageAsset] is the design's own photograph, bundled from
/// the Figma file; [icon] and [tint] are the fallback for items the design
/// does not photograph.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.description,
    required this.icon,
    required this.tint,
    this.oldPrice,
    this.rating,
    this.reviewCount,
    this.imageAsset,
    this.pictureUrl,
    this.optionGroups = const <OptionGroup>[],
    this.tags = const <String>[],
  });

  final String id;
  final String name;
  final String brand;
  final String category;
  final num price;
  final String description;
  final IconData icon;
  final int tint;
  final num? oldPrice;
  final double? rating;
  final int? reviewCount;

  /// The design's photograph for this item, or null when the design has none.
  final String? imageAsset;

  /// The catalogue's own photograph, when the item came from the API rather
  /// than from the bundled catalogue. One of the two is set, never both: an
  /// item from the API has a picture at a URL and no bundled file.
  final String? pictureUrl;

  final List<OptionGroup> optionGroups;

  /// The tags the design draws over the photo, in its order.
  final List<String> tags;

  bool get isDiscounted => oldPrice != null && oldPrice! > price;
}
