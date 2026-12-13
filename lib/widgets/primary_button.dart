import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../motion/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'press_scale.dart';

/// The coral call to action used on every screen.
///
/// It presses in slightly under the finger, and the tint of the fill changes
/// with the tone instead of snapping.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.trailingLabel,
    this.icon,
    this.expanded = true,
    this.tone = ButtonTone.primary,
    this.radius = 16,
    this.height = 54,
    this.shadow = true,
    super.key,
  });

  final String label;
  final String? trailingLabel;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expanded;
  final ButtonTone tone;

  /// The frame's own corner radius, where a screen draws a different one.
  final double radius;

  /// The frame's own button height, where a screen draws a different one.
  final double height;

  /// The frame draws the auth screens' button flat, without the coral glow.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final Color background = switch (tone) {
      ButtonTone.primary => enabled ? AppColors.primary : AppColors.primary.withValues(alpha: 0.45),
      ButtonTone.soft => AppColors.primarySoft,
      ButtonTone.ghost => AppColors.surfaceSoft,
    };
    final Color foreground = switch (tone) {
      ButtonTone.primary => Colors.white,
      ButtonTone.soft => AppColors.primary,
      ButtonTone.ghost => AppColors.ink,
    };

    return SizedBox(
      width: expanded ? double.infinity : null,
      height: height,
      child: PressScale(
        scale: 0.98,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.base),
          curve: AppMotion.enter,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: shadow && tone == ButtonTone.primary && enabled
                ? <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
            child: InkWell(
              onTap: onPressed == null
                  ? null
                  : () {
                      Haptics.press();
                      onPressed!();
                    },
              borderRadius: BorderRadius.circular(radius),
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
        ),
      ),
    );
  }
}

enum ButtonTone { primary, soft, ghost }
