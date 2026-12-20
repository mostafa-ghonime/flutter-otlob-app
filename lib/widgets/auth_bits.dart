import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The rule between the form and the social buttons.
class OrDivider extends StatelessWidget {
  // Sentence case, and it says what it divides to rather than leaving a
  // fragment of a sentence sitting between two lines.
  const OrDivider({this.label = 'or continue with', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(child: Divider()),
        // The label keeps its own width and the two rules share what is left.
        // Given a share of the width instead, a sentence breaks in the middle
        // of itself and reads as two fragments; at a large text size it says
        // the one word that carries the meaning rather than half of each.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            MediaQuery.textScalerOf(context).scale(14) > 20 ? 'or' : label,
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(fontSize: 11.5),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// One outlined social sign in button.
class SocialButton extends StatelessWidget {
  const SocialButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final String label;

  /// The mark drawn in the app's own hand. It used to be an SVG asset, and
  /// the assets it pointed at were removed with the borrowed set, which left
  /// the first screen of the app asking for a file that was not there.
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: 49,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: icon,
          label: Text(
            label,
            style: AppTextStyles.meta.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.line),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OtlobRadius.sm),
            ),
            backgroundColor: AppColors.surface,
          ),
        ),
      ),
    );
  }
}

/// "Already have an account ? Login" footer line.
class AuthLink extends StatelessWidget {
  const AuthLink({
    required this.prompt,
    required this.actionLabel,
    required this.onPressed,
    super.key,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(prompt, style: AppTextStyles.meta),
        FocusRing(
          onTap: onPressed,
          child: Text(
            actionLabel,
            style: AppTextStyles.meta.copyWith(
              color: AppColors.primaryStrong,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
