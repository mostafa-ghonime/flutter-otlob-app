import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// "Or With" rule between the form and the social buttons.
class OrDivider extends StatelessWidget {
  const OrDivider({this.label = 'Or With', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: AppTextStyles.meta.copyWith(fontSize: 11.5)),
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
    required this.iconAsset,
    required this.onPressed,
    this.iconColor = AppColors.ink,
    super.key,
  });

  final String label;

  /// The brand mark as an SVG asset, as the frame draws it.
  final String iconAsset;
  final VoidCallback onPressed;

  /// The brand's own colour, where the frame draws the mark in it.
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: 49,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: SvgPicture.asset(
            iconAsset,
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
          label: Text(label, style: AppTextStyles.meta.copyWith(color: AppColors.ink, fontWeight: FontWeight.w500)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.line),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
    this.iconColor = AppColors.ink,
    super.key,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onPressed;

  /// The brand's own colour, where the frame draws the mark in it.
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(prompt, style: AppTextStyles.meta),
        GestureDetector(
          onTap: onPressed,
          child: Text(
            actionLabel,
            style: AppTextStyles.meta.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
