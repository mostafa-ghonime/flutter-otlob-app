import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// Horizontal row of selectable pills. Used for the sort row on the filter
/// screen and the All / Open Now / Fast Delivery / Offers row on the browse
/// list.
class FilterPillBar extends StatelessWidget {
  const FilterPillBar({
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
    this.scrollable = false,
    this.icons,
    super.key,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool scrollable;

  /// Optional trailing glyph per option, drawn as a real icon rather than a
  /// character from the text face, which does not carry the sort arrows.
  final List<IconData?>? icons;

  @override
  Widget build(BuildContext context) {
    final pills = <Widget>[
      for (int i = 0; i < options.length; i++)
        Padding(
          padding: EdgeInsets.only(right: i == options.length - 1 ? 0 : 8),
          child: _Pill(
            label: options[i],
            icon: icons != null && i < icons!.length ? icons![i] : null,
            selected: i == selectedIndex,
            onTap: () => onSelected(i),
          ),
        ),
    ];

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: pills),
      );
    }
    return Wrap(spacing: 8, runSpacing: 8, children: pills);
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FocusRing(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.pill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: AppTextStyles.meta.copyWith(
                color: selected ? Colors.white : AppColors.inkSoft,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            if (icon != null) ...<Widget>[
              const SizedBox(width: 4),
              Icon(
                icon,
                size: 13,
                color: selected ? Colors.white : AppColors.inkSoft,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
