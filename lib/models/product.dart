import 'package:flutter/widgets.dart';

import 'option_group.dart';

/// A sellable item. [imageAsset] is the design's own photograph, cropped from
/// the Figma frame; [icon] and [tint] are the fallback for items the design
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
    this.optionGroups = const <OptionGroup>[],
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
  final List<OptionGroup> optionGroups;

  bool get isDiscounted => oldPrice != null && oldPrice! > price;

  /// The design photographs three drinks; every other item keeps the tinted
  /// icon so a card never shows a photograph of something else.
  String? get imageAsset {
    final String key = name.toLowerCase();
    if (key.contains('frappuccino')) return 'assets/images/frappuccino.png';
    if (key.contains('latte')) return 'assets/images/vanilla_latte.png';
    if (key.contains('mocha')) return 'assets/images/dark_mocha.png';
    // The frame cuts this card off at the phone edge, so the design's own
    // donut pictogram from its category set stands in for the photograph.
    if (key.contains('donut')) return 'assets/icons/cat_donuts.png';
    return null;
  }
}
