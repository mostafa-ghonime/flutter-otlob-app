/// One choice inside an option group, for example "Extra Spicy +EGP 10".
class ProductOption {
  const ProductOption({
    required this.id,
    required this.label,
    this.extraPrice = 0,
    this.note,
    this.priceText,
  });

  final String id;
  final String label;
  final num extraPrice;
  final String? note;
  final String? priceText;

  /// What the row prints on the right. The frame writes one option as
  /// "Included" and one as a negative delta, so the text can be given rather
  /// than derived. Row 118.
  String get priceLabel {
    if (priceText != null) {
      return priceText!;
    }
    if (extraPrice < 0) {
      return '-EGP ${(-extraPrice).toStringAsFixed(0)}';
    }
    return '+EGP ${extraPrice.toStringAsFixed(0)}';
  }
}

/// A required or optional group of choices on a product page.
class OptionGroup {
  const OptionGroup({
    required this.id,
    required this.title,
    required this.options,
    this.required = false,
    this.defaultOptionId,
    this.subtitle,
    this.badge,
  });

  /// The word in the chip beside the group's title. The frame writes `Pick 1`
  /// over the spice group and `Required` over the size group. Row 176.
  final String? badge;

  /// A required group always carries a chip, so a group that does not name its
  /// own word keeps the app's `Pick 1`.
  String? get chipLabel => badge ?? (required ? 'Pick 1' : null);

  final String id;
  final String title;
  final List<ProductOption> options;
  final bool required;
  final String? defaultOptionId;

  /// A second line under the group title, as the frame draws it.
  final String? subtitle;

  ProductOption get defaultOption {
    final String? id = defaultOptionId;
    if (id == null) {
      return options.first;
    }
    return options.firstWhere(
      (ProductOption option) => option.id == id,
      orElse: () => options.first,
    );
  }
}
