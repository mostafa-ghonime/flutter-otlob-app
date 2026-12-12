import 'package:flutter/widgets.dart';

/// A browse category, drawn as a tinted tile with an icon in the design.
class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.tint,
  });

  final String id;
  final String name;
  final IconData icon;
  final int tint;

  /// The design draws each category with its own pictogram; this is that
  /// pictogram, cropped from the frame at the size the frame draws it.
  String get imageAsset => 'assets/icons/cat_$id.png';
}

/// A coffee brand, drawn as a chip on Home and a row on Explore.
class Brand {
  const Brand({
    required this.id,
    required this.name,
    required this.initials,
    required this.tint,
  });

  final String id;
  final String name;
  final String initials;
  final int tint;
}
