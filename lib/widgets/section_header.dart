import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.eyebrow = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The Explore frame sets its section labels as small uppercase letterspaced
  /// text rather than a bold title.
  final bool eyebrow;

  @override
  Widget build(BuildContext context) {
    final label = LabelType(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            eyebrow ? title.toUpperCase() : title,
            style: eyebrow
                ? AppTextStyles.meta.copyWith(
                    fontSize: 10,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  )
                : AppTextStyles.section,
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(subtitle!, style: AppTextStyles.meta),
          ],
        ],
      ),
    );

    // At a large text size the action beside the label leaves the label less
    // room than one word needs, and a word with no space in it can only break
    // inside itself: "Categories" became "Categorie" and "s". So the header
    // stacks and the label gets the whole line.
    // At a large text size the label takes its own line, but the action stays
    // a label-sized control under it rather than growing into a second heading
    // at heading size.
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 20;
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          label,
          if (actionLabel != null)
            Align(
              alignment: Alignment.centerLeft,
              child: LabelType(child: _action()),
            ),
        ],
      );
    }

    return Row(
      children: <Widget>[
        Expanded(child: label),
        if (actionLabel != null) _action(),
      ],
    );
  }

  Widget _action() {
    return Builder(
      builder: (context) => FocusHalo(
        radius: 10,
        child: TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            actionLabel!,
            style: AppTextStyles.meta.copyWith(
              color: AppColors.primaryStrong,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
