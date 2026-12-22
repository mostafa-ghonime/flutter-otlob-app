import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The one small label the app puts beside a section title: `Pick 1`,
/// `Required`, `Freeform`.
///
/// It is a label, not a button: it never takes a tap, so it carries no state
/// and no hover. One size, one weight and one tracking wherever it appears,
/// because a reader learns this shape once and should not have to re-read it
/// on the next screen. Ink is the strong brand, which is the only coral that
/// clears 4.5:1 on the soft fill at this size.
class MetaChip extends StatelessWidget {
  const MetaChip(this.label, {super.key});

  final String label;

  static const double fontSize = 10;
  static const FontWeight fontWeight = FontWeight.w600;
  static const double tracking = 0.2;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(OtlobRadius.card),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.meta.copyWith(
          fontSize: fontSize,
          height: 1.2,
          letterSpacing: tracking,
          color: AppColors.primaryStrong,
          fontWeight: fontWeight,
        ),
      ),
    );
  }
}
