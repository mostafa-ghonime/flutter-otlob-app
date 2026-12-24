import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';

/// The colour a category's tile is washed in.
///
/// The colour is taken from the thing the category is: coffee brown for the
/// coffee, matcha green for the matcha, tomato for the pizza, leaf for the
/// salad. A tile's surface is that colour at 20% over the app's paper, so the
/// page has a colour logic a reader can feel rather than a set of pastels
/// somebody picked. The picture on the tile is the category's own drawn mark;
/// this file is only the wash underneath it.
abstract final class CategoryTint {
  static const Map<String, Color> _colours = <String, Color>{
    'frappuccino': Color(0xFFD9A16A),
    'latte': Color(0xFFC98B58),
    'mocha': Color(0xFF7B4B33),
    'macchiato': Color(0xFFA9683F),
    'matcha': Color(0xFF7FAE6B),
    'cake': Color(0xFFE8A0A0),
    'donuts': Color(0xFFD98A76),
    // The rail and the bento name the same category two ways - the rail's
    // cuisine is 'salads', the browse tile is 'salad' - so both keys exist.
    'salad': Color(0xFF6FA55F),
    'salads': Color(0xFF6FA55F),
    'burgers': Color(0xFFC98A4B),
    'pizza': Color(0xFFE0A24C),
    'sushi': Color(0xFF8FA3A8),
    'desserts': Color(0xFFE0A8A0),
  };

  /// The tile's surface for a category: its own colour over the app's paper.
  static Color of(String categoryId) {
    final base = _colours[categoryId] ?? const Color(0xFFC9B7A2);
    return Color.lerp(OtlobColors.surfaceAlt, base, 0.20)!;
  }
}
