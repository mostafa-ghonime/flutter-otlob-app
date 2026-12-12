/// One choice inside an option group, for example "Extra Spicy +EGP 10".
class ProductOption {
  const ProductOption({
    required this.id,
    required this.label,
    this.extraPrice = 0,
    this.note,
  });

  final String id;
  final String label;
  final num extraPrice;
  final String? note;

  String get priceLabel =>
      extraPrice == 0 ? 'Included' : '+EGP ${extraPrice.toStringAsFixed(0)}';
}

/// A required or optional group of choices on a product page.
class OptionGroup {
  const OptionGroup({
    required this.id,
    required this.title,
    required this.options,
    this.required = false,
    this.defaultOptionId,
  });

  final String id;
  final String title;
  final List<ProductOption> options;
  final bool required;
  final String? defaultOptionId;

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
