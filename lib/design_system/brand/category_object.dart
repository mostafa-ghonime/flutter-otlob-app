import 'package:material_ui/material_ui.dart';

/// The rendered object a category is shown by.
///
/// A category used to be a line drawing in the mark's hand. That is right for a
/// 24pt glyph inside a chip, and too thin for a tile that is the subject of its
/// own card: at tile size the eye wants the thing itself, with a highlight and
/// a contact shadow. These are the Fluent Emoji 3D objects, MIT licensed, one
/// set for the whole app so the tiles read as siblings. See
/// assets/imagery/SOURCES.md for the licence and every source URL.
class CategoryObject {
  const CategoryObject._();

  static const String _dir = 'assets/imagery/icons3d';

  /// Category id to object. A category that is not here keeps its drawn glyph,
  /// which is the same rule the rest of the design system follows: a picture
  /// that does not exist is never faked.
  static const Map<String, String> _objects = <String, String>{
    'frappuccino': '$_dir/cup_with_straw_3d.png',
    'latte': '$_dir/hot_beverage_3d.png',
    'mocha': '$_dir/teacup_without_handle_3d.png',
    'macchiato': '$_dir/tumbler_glass_3d.png',
    'matcha': '$_dir/teacup_without_handle_3d.png',
    'cake': '$_dir/shortcake_3d.png',
    'donuts': '$_dir/doughnut_3d.png',
    'salad': '$_dir/green_salad_3d.png',
    'burgers': '$_dir/hamburger_3d.png',
    'pizza': '$_dir/pizza_3d.png',
    'sushi': '$_dir/sushi_3d.png',
    'desserts': '$_dir/ice_cream_3d.png',
  };

  /// The object for a category, or null when it has no rendered picture and
  /// should be drawn instead.
  static String? assetFor(String categoryId) => _objects[categoryId];

  /// The colour each object is made of, taken from the object itself: coffee
  /// brown for the coffee, matcha green for the matcha, tomato for the pizza,
  /// leaf for the salad. A tile's tint is this colour at 13% over paper, so the
  /// page has a colour logic a reader can feel rather than a set of pastels
  /// somebody picked.
  static const Map<String, Color> _colours = <String, Color>{
    'frappuccino': Color(0xFFD9A16A),
    'latte': Color(0xFFC98B58),
    'mocha': Color(0xFF7B4B33),
    'macchiato': Color(0xFFA9683F),
    'matcha': Color(0xFF7FAE6B),
    'cake': Color(0xFFE8A0A0),
    'donuts': Color(0xFFD98A76),
    'salad': Color(0xFF6FA55F),
    'salads': Color(0xFF6FA55F),
    'burgers': Color(0xFFC98A4B),
    'pizza': Color(0xFFE0A24C),
    'sushi': Color(0xFF8FA3A8),
    'desserts': Color(0xFFE0A8A0),
  };

  /// The tile's surface for a category: its object's colour, taken down to a
  /// tint over the app's paper.
  static Color tintFor(String categoryId) {
    final Color base = _colours[categoryId] ?? const Color(0xFFC9B7A2);
    return Color.lerp(const Color(0xFFFBF7F2), base, 0.20)!;
  }
}
