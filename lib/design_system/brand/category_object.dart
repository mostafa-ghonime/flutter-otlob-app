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
    'latte': '$_dir/teacup_without_handle_3d.png',
    'mocha': '$_dir/hot_beverage_3d.png',
    'macchiato': '$_dir/bubble_tea_3d.png',
    'matcha': '$_dir/teapot_3d.png',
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
}
