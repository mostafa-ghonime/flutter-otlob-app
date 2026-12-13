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
    this.radius = 12,
    this.showBorder = true,
    super.key,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilter;
  final bool showFilter;
  final bool showMic;
  final int badgeCount;

  /// Corner radius. The frames disagree: home draws a rounded rectangle, the
  /// restaurants screen a full pill. Rows 139 and 140.
  final double radius;

  /// The frames draw no stroke on the field; the hairline was the build's own.
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Container(
            height: 47,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(radius),
              border: showBorder
                  ? Border.all(color: AppColors.line)
                  : Border.all(color: Colors.transparent),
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
          // The frame draws this as a pale pink circle with no border: 34
          // across, fill #FFF5F3 sampled off the crop. Row 141.
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: AppColors.primaryTint,
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              const Icon(Icons.filter_alt_outlined, size: 18, color: AppColors.primary),
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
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
