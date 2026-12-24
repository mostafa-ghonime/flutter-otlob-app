import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// Compact minus / count / plus control used on the cart and the product page.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.canDecrement = true,
    this.compact = false,
    this.diameter,
    super.key,
  });

  final int quantity;
  final VoidCallback onDecrement;

  /// False at the bottom of the range. The button then looks unavailable,
  /// because a control that is drawn live and does nothing when pressed is the
  /// defect this whole sweep exists to catch.
  final bool canDecrement;
  final VoidCallback onIncrement;
  final bool compact;

  /// Circle size, when a screen needs the frame's own value rather than the
  /// shared one. The cart draws 36. Row 103.
  final double? diameter;

  @override
  Widget build(BuildContext context) {
    final size = diameter ?? (compact ? 26 : 30);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(OtlobRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: Icons.remove_rounded,
            size: size,
            semanticLabel: 'Decrease quantity',
            onTap: onDecrement,
            enabled: canDecrement,
          ),
          SizedBox(
            width: compact ? 22 : 28,
            child: AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.fast),
              transitionBuilder: (child, animation) {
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
                style: AppTextStyles.cardTitle.copyWith(
                  fontSize: compact ? 12 : 13,
                ),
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

class _StepButton extends StatefulWidget {
  const _StepButton({
    required this.icon,
    required this.size,
    required this.semanticLabel,
    required this.onTap,
    this.filled = false,
    this.enabled = true,
  });

  final IconData icon;
  final double size;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool filled;
  final bool enabled;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    // The same ring the buttons use, so the keyboard answers the same way on a
    // stepper as it does on the call to action. Ink on coral, never white:
    // white on the coral measures 2.76:1 and is not readable.
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        // A disabled step draws no hover ring and no click cursor: nothing
        // may look pressable that cannot be pressed.
        onShowHoverHighlight: widget.enabled
            ? (value) => setState(() => _hovered = value)
            : null,
        mouseCursor:
            widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          // No handler at all when it cannot do anything, so the control is
          // inert by construction rather than by a guard inside the callback.
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.fast),
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.filled ? AppColors.primary : AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: _hovered && !widget.filled
                    ? AppColors.inkSoft
                    : (widget.filled ? AppColors.primary : AppColors.line),
              ),
              boxShadow: OtlobFocus.shadows(focused: _focused),
            ),
            child: Icon(
              widget.icon,
              size: widget.size * 0.52,
              color: widget.enabled
                  ? (widget.filled ? AppColors.ink : AppColors.inkSoft)
                  : AppColors.muted.withValues(alpha: 0.6),
            ),
          ),
        ),
      ),
    );
  }
}
