import 'package:otlob_app/data/catalog.dart';

/// The photograph a large stage stands on.
///
/// A drawn mark is made for small sizes: at 24 to 50 points it reads as a
/// symbol, and blown up to a hero it reads as a crude drawing. So a stage that
/// is large carries the catalogue's own photograph where the catalogue has
/// one, and only falls back to a mark when there is no picture to stand on.
///
/// These two lookups are the whole rule, in one place, so a new large stage
/// asks for a photograph instead of reaching for a glyph.
abstract final class StagePhoto {
  /// The first dish in [categoryId] that has a real photograph.
  static String? forCategory(String categoryId) {
    for (final dish in Catalog.productsForCategory(categoryId)) {
      final String? photo = dish.imageAsset;
      if (photo != null) return photo;
    }
    return null;
  }

  /// The first dish [brandName] sells that has a real photograph.
  static String? forBrand(String brandName) {
    for (final dish in Catalog.productsForBrand(brandName)) {
      final String? photo = dish.imageAsset;
      if (photo != null) return photo;
    }
    return null;
  }
}
