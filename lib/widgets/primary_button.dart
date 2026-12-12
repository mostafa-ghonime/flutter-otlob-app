import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The coral call to action used on every screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.trailingLabel,
    this.icon,
    this.expanded = true,
    this.tone = ButtonTone.primary,
    super.key,
  });

  final String label;
  final String? trailingLabel;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expanded;
  final ButtonTone tone;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final Color background = switch (tone) {
      ButtonTone.primary => enabled ? AppColors.primary : AppColors.primary.withValues(alpha: 0.45),
      ButtonTone.soft => AppColors.primaryTint,
      ButtonTone.ghost => AppColors.surfaceSoft,
    };
    final Color foreground = switch (tone) {
      ButtonTone.primary => Colors.white,
      ButtonTone.soft => AppColors.primary,
      ButtonTone.ghost => AppColors.ink,
    };

    return SizedBox(
      width: expanded ? double.infinity : null,
      height: 54,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 19, color: foreground),
                    const SizedBox(width: 9),
                  ],
                  Text(label, style: AppTextStyles.button.copyWith(color: foreground)),
                  if (trailingLabel != null) ...<Widget>[
                    const SizedBox(width: 8),
                    Text(
                      '· $trailingLabel',
                      style: AppTextStyles.button.copyWith(
                        color: foreground.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum ButtonTone { primary, soft, ghost }
