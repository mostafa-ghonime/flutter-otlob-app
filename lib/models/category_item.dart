import 'package:flutter/widgets.dart';

/// A browse category, drawn as a tinted tile with an icon in the design.
class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.tint,
    this.pictureUrl,
  });

  final String id;
  final String name;
  final IconData icon;
  final int tint;

  /// The name the drawn mark is chosen by. The shop's id is a number and the
  /// glyph set is keyed by what the category is called, so the mark follows the
  /// name: a tile that switched on the id drew the house cup for every one of
  /// the shop's eight categories.
  String get glyph => name.toLowerCase();

  /// The category's own photograph, as the shop sends it. Null when the shop
  /// sends none, and then the large tile draws the name on the app's own
  /// surface rather than a photograph of some dish inside the category.
  final String? pictureUrl;

  /// The category's pictogram is drawn in the mark's own hand, at
  /// lib/design_system/glyphs/category_glyph.dart. There is no file: the last
  /// cropped icon set left the tree with this change.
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
