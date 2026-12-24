import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/focus.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// Search bar with the coral filter button the design puts on the right.
class SearchField extends StatefulWidget {
  const SearchField({
    required this.hint,
    this.controller,
    this.onChanged,
    this.onSubmitted,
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

  /// What the keyboard's search key does. The field used to take a query and
  /// keep it: the keyboard collapsed and nothing else happened.
  final ValueChanged<String>? onSubmitted;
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
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  bool _focused = false;
  final FocusNode _node = FocusNode(debugLabel: 'SearchField');

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);
  }

  void _onFocus() {
    if (_node.hasFocus != _focused && mounted) {
      setState(() => _focused = _node.hasFocus);
    }
  }

  @override
  void dispose() {
    _node
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hint;
    final radius = widget.radius;
    return Row(
      children: <Widget>[
        Expanded(
          child: Container(
            height: 47,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: _focused
                    ? OtlobFocus.ring
                    : widget.showBorder
                    ? AppColors.line
                    : Colors.transparent,
                width: _focused ? OtlobFocus.ringWidth : 1,
              ),
              boxShadow: OtlobFocus.shadows(focused: _focused),
            ),
            child: Row(
              children: <Widget>[
                const SizedBox(width: 14),
                const Icon(Icons.search, size: 20, color: AppColors.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    focusNode: _node,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    controller: widget.controller,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    textInputAction: TextInputAction.search,
                    style: AppTextStyles.body.copyWith(color: AppColors.ink),
                    decoration: InputDecoration(
                      // A hint that cannot fit is shortened to its first
                      // words rather than chopped mid-word: "Search coff..." is
                      // a label cut in half.
                      hintText: MediaQuery.textScalerOf(context).scale(14) > 20
                          // One word at a large size: even the first phrase
                          // was too wide and came out as "Search coff...".
                          ? hint.split(',').first.split(' ').first
                          : hint,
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
                if (widget.showMic)
                  const Icon(
                    Icons.mic_none_rounded,
                    size: 20,
                    color: AppColors.muted,
                  ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
        if (widget.showFilter) ...<Widget>[
          const SizedBox(width: 10),
          _FilterButton(onTap: widget.onFilter, badgeCount: widget.badgeCount),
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
      child: FocusRing(
        shape: BoxShape.circle,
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
              const Icon(
                Icons.filter_alt_outlined,
                size: 18,
                color: AppColors.primaryStrong,
              ),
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
