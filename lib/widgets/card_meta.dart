import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';

/// The two pieces of metadata every dish card prints, drawn one way.
///
/// The full-width card and the two-up cards used to print the same money in two
/// different shapes: a muted sentence on the large card and a bold figure with a
/// small unit on the small one. The same dish read as if it came from two apps,
/// so both sizes now draw these widgets and only the type sizes change.

/// Where the dish comes from, on the photograph's top-left corner.
class PhotoBrandTag extends StatelessWidget {
  const PhotoBrandTag({required this.brand, this.fontSize = 9.5, super.key});

  final String brand;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 0.85,
        vertical: fontSize * 0.32,
      ),
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(OtlobRadius.card),
      ),
      child: Text(
        // One meaning for the chip, on every card: where the dish comes from.
        // Home used to label the same chip with a category and the filter
        // screens with a brand, so the same corner meant two different facts
        // depending on the screen.
        brand,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.meta.copyWith(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// The price: the figure at reading weight, the unit small beside it, and the
/// old price struck through when the dish is discounted.
class PriceLine extends StatelessWidget {
  const PriceLine({
    required this.product,
    this.figureSize = 17,
    this.unitSize = 10,
    super.key,
  });

  final Product product;
  final double figureSize;
  final double unitSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // A discounted card carries three texts on this line, so each one is
        // allowed to shrink rather than overflow the card it sits in.
        Flexible(
          child: Text(
            '${product.price}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.price.copyWith(fontSize: figureSize),
          ),
        ),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            'EGP',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(fontSize: unitSize),
          ),
        ),
        if (product.isDiscounted)
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Text(
              formatEgp(product.oldPrice!),
              style: AppTextStyles.meta.copyWith(
                fontSize: unitSize * 0.95,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
      ],
    );
  }
}
