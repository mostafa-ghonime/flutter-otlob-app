import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/press_scale.dart';

/// The one way the app offers "browse all restaurants".
///
/// Home drew it as an ink bar and Explore drew the same action as a pale ghost
/// button, which reads as one primary action and one disabled one on two
/// screens a tap apart. One widget, one tone, one pressed state, so the action
/// looks the same wherever it appears.
class BrowseAllButton extends StatelessWidget {
  const BrowseAllButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Browse all restaurants',
      child: PressScale(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(OtlobRadius.xl),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.storefront_rounded,
                  size: 26,
                  color: Colors.white,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Browse all restaurants',
                    style: AppTextStyles.cardTitle.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
