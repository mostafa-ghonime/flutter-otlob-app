import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/press_scale.dart';

/// One row in the profile menu: icon chip, title, subtitle, chevron.
///
/// The chip's colour comes from the palette, not from a per-row guess. The
/// four rows used to carry blue, pink, purple and red, invented one at a time,
/// which is how a menu ends up looking like four different apps. Two tones are
/// documented below and every row takes one of them.
///
/// The row answers the finger with a press and the keyboard with the coral
/// ring, like every other surface in the app.
class MenuTile extends StatefulWidget {
  const MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.emphasis = false,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// The one row a person comes to this page for takes the coral chip; the
  /// rest take the neutral one. That is the whole colour rule for the menu.
  final bool emphasis;

  final VoidCallback? onTap;

  @override
  State<MenuTile> createState() => _MenuTileState();
}

class _MenuTileState extends State<MenuTile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final tint = widget.emphasis
        ? AppColors.primaryTint
        : AppColors.surfaceSoft;
    final iconColor = widget.emphasis
        ? AppColors.primaryStrong
        : AppColors.inkSoft;
    return FocusableActionDetector(
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      mouseCursor: SystemMouseCursors.click,
      child: PressScale(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(OtlobRadius.field),
            boxShadow: OtlobFocus.shadows(focused: _focused),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(widget.icon, size: 21, color: iconColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.title,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.subtitle,
                      style: AppTextStyles.meta.copyWith(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
