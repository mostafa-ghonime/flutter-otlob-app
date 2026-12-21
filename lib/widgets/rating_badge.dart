import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

String _short(int value) {
  if (value < 1000) {
    return '$value';
  }
  final thousands = value / 1000;
  return '${thousands.toStringAsFixed(thousands < 10 ? 1 : 0)}k';
}

class RatingBadge extends StatelessWidget {
  const RatingBadge({
    required this.rating,
    this.reviews,
    this.compact = false,
    super.key,
  });

  final double rating;

  /// The count of reviews, when the badge is the only place the rating is
  /// stated. It goes inside the pill: a score in a pill with its count beside
  /// it in loose type reads as two objects, one of them cut off.
  final int? reviews;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.star_rounded, size: 13, color: Color(0xFFF5A524)),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.meta.copyWith(
              color: AppColors.inkSoft,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 10.5 : 11.5,
            ),
          ),
          if (reviews != null) ...<Widget>[
            const SizedBox(width: 4),
            Text(
              '(${_short(reviews!)})',
              style: AppTextStyles.meta.copyWith(
                color: AppColors.muted,
                fontSize: compact ? 9.5 : 10.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
