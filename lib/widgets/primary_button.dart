import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/motion/haptics.dart';
import 'package:otlob_app/widgets/press_scale.dart';

/// The call to action, and the one place its seven states are defined.
///
/// The fill is the coral and the label is ink, not white: white on the coral
/// measured 2.76:1 and ink on it measures 6.38:1. The colour of the brand stays
/// exactly as the frames draw it; only what sits on it changed.
///
/// States: default, hover (lifts a step), focus (the ring, from the keyboard
/// only), pressed (scales under the finger), loading (keeps its width, so the
/// layout does not jump), disabled, and the two quieter tones the frames use.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.trailingLabel,
    this.icon,
    this.expanded = true,
    this.tone = ButtonTone.primary,
    this.radius = OtlobRadius.field,
    this.height = 54,
    this.isLoading = false,
    this.shadow = true,
    this.autofocus = false,
    this.focusNode,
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

  /// A press that is in flight: the label stays, a spinner takes the icon slot.
  final bool isLoading;

  /// The auth screens draw their button flat, without the lift.
  final bool shadow;

  /// For the gallery and for a screen whose only action is this button.
  final bool autofocus;

  /// Lets a screen move focus to the button, so the ring can land on it in
  /// response to something else on the page.
  final FocusNode? focusNode;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  Color get _background => switch (widget.tone) {
    ButtonTone.primary =>
      _enabled ? OtlobColors.brand : OtlobColors.brand.withValues(alpha: 0.38),
    ButtonTone.soft => OtlobColors.brandSoft,
    ButtonTone.ghost => OtlobColors.surfaceSoft,
  };

  Color get _foreground => switch (widget.tone) {
    ButtonTone.primary =>
      _enabled
          ? OtlobColors.onBrand
          : OtlobColors.onBrand.withValues(alpha: 0.55),
    ButtonTone.soft => OtlobColors.brandStrong,
    ButtonTone.ghost => OtlobColors.ink,
  };

  List<BoxShadow> get _shadow {
    if (_focused) {
      return OtlobFocus.shadows(focused: true);
    }
    if (!_enabled || widget.tone != ButtonTone.primary || !widget.shadow) {
      return OtlobElevation.none;
    }
    return _hovered ? OtlobElevation.mid : OtlobElevation.low;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.expanded ? double.infinity : null,
      height: widget.height,
      child: FocusableActionDetector(
        enabled: _enabled,
        autofocus: widget.autofocus,
        focusNode: widget.focusNode,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: PressScale(
          scale: 0.98,
          child: AnimatedContainer(
            duration: OtlobMotion.of(context, OtlobMotion.fast),
            curve: OtlobMotion.enter,
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(widget.radius),
              boxShadow: _shadow,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(widget.radius),
              child: InkWell(
                onTap: _enabled
                    ? () {
                        Haptics.press();
                        widget.onPressed!();
                      }
                    : null,
                borderRadius: BorderRadius.circular(widget.radius),
                splashColor: OtlobColors.onBrand.withValues(alpha: 0.08),
                highlightColor: OtlobColors.onBrand.withValues(alpha: 0.04),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (widget.isLoading) ...<Widget>[
                          SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _foreground,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ] else if (widget.icon != null) ...<Widget>[
                          Icon(widget.icon, size: 19, color: _foreground),
                          const SizedBox(width: 9),
                        ],
                        Text(
                          widget.label,
                          style: OtlobType.button.copyWith(color: _foreground),
                        ),
                        if (widget.trailingLabel != null) ...<Widget>[
                          const SizedBox(width: 8),
                          Text(
                            '· ${widget.trailingLabel}',
                            style: OtlobType.button.copyWith(
                              color: _foreground.withValues(alpha: 0.72),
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
      ),
    );
  }
}

enum ButtonTone { primary, soft, ghost }
