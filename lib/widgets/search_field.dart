import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Search bar with the coral filter button the design puts on the right.
class SearchField extends StatelessWidget {
  const SearchField({
    required this.hint,
    this.controller,
    this.onChanged,
    this.onFilter,
    this.showFilter = true,
    this.showMic = false,
    this.badgeCount = 0,
    super.key,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilter;
  final bool showFilter;
  final bool showMic;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: <Widget>[
                const SizedBox(width: 14),
                const Icon(Icons.search, size: 20, color: AppColors.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    style: AppTextStyles.body.copyWith(color: AppColors.ink),
                    decoration: InputDecoration(
                      hintText: hint,
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintStyle: AppTextStyles.bodyMuted,
                    ),
                  ),
                ),
                if (showMic)
                  const Icon(Icons.mic_none_rounded, size: 20, color: AppColors.muted),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
        if (showFilter) ...<Widget>[
          const SizedBox(width: 10),
          _FilterButton(onTap: onFilter, badgeCount: badgeCount),
        ],
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({this.onTap, this.badgeCount = 0});

  final VoidCallback? onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Filters',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              const Icon(Icons.tune_rounded, size: 21, color: Colors.white),
              if (badgeCount > 0)
                Positioned(
                  top: 9,
                  right: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    height: 15,
                    constraints: const BoxConstraints(minWidth: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$badgeCount',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.primary,
                        fontSize: 9,
                        letterSpacing: 0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
