import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/design_system/tokens/motion.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/press_scale.dart';

/// Where a chip is being drawn.
enum MgChipTone {
  /// On paper, next to body copy: a quiet pill with a hairline.
  quiet,

  /// On a photograph: ink held back so the picture still reads through it.
  onPhoto,

  /// The brand colour, filled, for the one chip that is chosen.
  brand,
}

/// Every pill in the app: a fact, a filter, a category, a brand tag.
///
/// One widget so a chip on the home screen and a chip on a restaurant page are
/// visibly the same object: the same icon-to-text ratio, the same height, the
/// same selected state. The icon is sized from the label's own type size rather
/// than given a number of its own, which is what keeps it reading as part of
/// the word instead of a mark parked beside it.
class MgChip extends StatelessWidget {
  const MgChip({
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    this.tone = MgChipTone.quiet,
    this.iconColor,
    this.fontSize = 11.5,
    this.expand = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final MgChipTone tone;

  /// Overrides the icon's colour where the chip states a status, such as an
  /// open kitchen.
  final Color? iconColor;

  final double fontSize;

  /// Lets the label give way inside a row instead of pushing the row past the
  /// screen, which is what a chip at 320 points and 2x text will otherwise do.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final bool filled = selected || tone == MgChipTone.brand;
    final Color background = switch (tone) {
      MgChipTone.onPhoto => OtlobColors.ink.withValues(alpha: 0.74),
      _ when filled => OtlobColors.brand,
      _ => OtlobColors.surface,
    };
    final Color foreground = switch (tone) {
      MgChipTone.onPhoto => Colors.white,
      _ when filled => OtlobColors.ink,
      _ => OtlobColors.inkSoft,
    };
    final Color border = switch (tone) {
      MgChipTone.onPhoto => Colors.white.withValues(alpha: 0.18),
      _ when filled => OtlobColors.brand,
      _ => OtlobColors.line,
    };
    final double height = fontSize * 2.3;
    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(
            icon,
            // Optically the icon sits at the cap height of the label, not at
            // its own idea of a size.
            size: fontSize * 1.18,
            color: iconColor ?? foreground,
          ),
          SizedBox(width: fontSize * 0.42),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(
              fontSize: fontSize,
              height: 1.1,
              fontWeight: filled ? FontWeight.w700 : FontWeight.w600,
              letterSpacing: filled ? 0.1 : 0,
              color: foreground,
            ),
          ),
        ),
      ],
    );

    final Widget chip = AnimatedContainer(
      duration: OtlobMotion.of(context, OtlobMotion.fast),
      curve: OtlobMotion.enter,
      height: height,
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(OtlobRadius.pill),
        border: Border.all(color: border),
        boxShadow: filled
            ? <BoxShadow>[
                BoxShadow(
                  color: OtlobColors.brand.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Center(widthFactor: 1, child: content),
    );

    final Widget answer = onTap == null
        ? chip
        : PressScale(scale: 0.94, onTap: onTap, child: chip);

    // The selected chip lifts a hair, so choosing one is a change you can see
    // at a glance rather than a colour that quietly swapped.
    return AnimatedScale(
      duration: OtlobMotion.of(context, OtlobMotion.fast),
      curve: OtlobMotion.press,
      scale: selected ? 1.03 : 1,
      child: answer,
    );
  }
}
