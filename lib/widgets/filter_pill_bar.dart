import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Horizontal row of selectable pills. Used for the sort row on the filter
/// screen and the All / Open Now / Fast Delivery / Offers row on the browse
/// list.
class FilterPillBar extends StatelessWidget {
  const FilterPillBar({
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
    this.scrollable = false,
    super.key,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pills = <Widget>[
      for (int i = 0; i < options.length; i++)
        Padding(
          padding: EdgeInsets.only(right: i == options.length - 1 ? 0 : 8),
          child: _Pill(
            label: options[i],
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
  const _Pill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? AppColors.primary : AppColors.line),
        ),
        child: Text(
          label,
          style: AppTextStyles.meta.copyWith(
            color: selected ? Colors.white : AppColors.inkSoft,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
