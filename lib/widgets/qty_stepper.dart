import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Compact minus / count / plus control used on the cart and the product page.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.compact = false,
    this.diameter,
    super.key,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final bool compact;

  /// Circle size, when a screen needs the frame's own value rather than the
  /// shared one. The cart draws 36. Row 103.
  final double? diameter;

  @override
  Widget build(BuildContext context) {
    final double size = diameter ?? (compact ? 26 : 30);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: Icons.remove_rounded,
            size: size,
            semanticLabel: 'Decrease quantity',
            onTap: onDecrement,
          ),
          SizedBox(
            width: compact ? 22 : 28,
            child: AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.fast),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.35),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                '$quantity',
                key: ValueKey<int>(quantity),
                textAlign: TextAlign.center,
                style: AppTextStyles.cardTitle.copyWith(fontSize: compact ? 12 : 13),
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            size: size,
            filled: true,
            semanticLabel: 'Increase quantity',
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.size,
    required this.semanticLabel,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final double size;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: filled ? AppColors.primary : AppColors.line),
          ),
          child: Icon(
            icon,
            size: size * 0.52,
            color: filled ? Colors.white : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}
