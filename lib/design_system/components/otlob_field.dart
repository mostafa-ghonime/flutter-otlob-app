import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';

/// The one text field: a label above, a hint inside, the ring when the
/// keyboard reaches it, and a clear button once it holds something.
///
/// It is a stateful widget for one reason: the ring. Flutter paints a focus
/// highlight only in a traditional (keyboard) input mode, and the field has to
/// answer with the same ring the buttons draw, so it tracks focus itself and
/// asks [OtlobFocus] for the shadows.
class OtlobField extends StatefulWidget {
  const OtlobField({
    required this.hint,
    this.label,
    this.controller,
    this.error,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.textInputAction,
    super.key,
  });

  final String hint;
  final String? label;
  final TextEditingController? controller;
  final String? error;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Given when the field should offer a clear button; it empties the field
  /// and tells the screen the query is gone.
  final VoidCallback? onClear;

  final TextInputAction? textInputAction;

  @override
  State<OtlobField> createState() => _OtlobFieldState();
}

class _OtlobFieldState extends State<OtlobField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller?.text.isNotEmpty ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          Text(
            widget.label!,
            style: OtlobType.meta.copyWith(
              color: OtlobColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
        ],
        AnimatedContainer(
          duration: OtlobMotion.fast,
          curve: OtlobMotion.enter,
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: OtlobColors.surface,
            borderRadius: BorderRadius.circular(OtlobRadius.field),
            border: Border.all(
              color: widget.error != null
                  ? OtlobColors.danger
                  : _focused
                  ? OtlobColors.brandStrong
                  : OtlobColors.line,
              width: _focused || widget.error != null ? 1.5 : 1,
            ),
            boxShadow: OtlobFocus.shadows(focused: _focused),
          ),
          child: Row(
            children: <Widget>[
              const OtlobIcon(
                kind: IconKind.search,
                size: 20,
                color: OtlobColors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Focus(
                  onFocusChange: (value) => setState(() => _focused = value),
                  child: TextField(
                    controller: widget.controller,
                    autofocus: widget.autofocus,
                    onChanged: (value) {
                      setState(() {});
                      widget.onChanged?.call(value);
                    },
                    onSubmitted: widget.onSubmitted,
                    textInputAction: widget.textInputAction,
                    style: OtlobType.body.copyWith(color: OtlobColors.ink),
                    cursorColor: OtlobColors.brandStrong,
                    decoration: InputDecoration(
                      // The app theme fills fields grey for the old design; this
                      // field draws its own surface, so the inner fill is off.
                      filled: false,
                      // A hint that cannot fit is shortened to its first
                      // words rather than chopped mid-word: "Search coff..." is
                      // a label cut in half, which is worse than a shorter one.
                      hintText: MediaQuery.textScalerOf(context).scale(14) > 20
                          ? widget.hint.split(',').first
                          : widget.hint,
                      hintStyle: OtlobType.body.copyWith(
                        color: OtlobColors.muted,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
              if (hasText && widget.onClear != null)
                IconButton(
                  onPressed: widget.onClear,
                  tooltip: 'Clear the search',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: OtlobColors.muted,
                  ),
                ),
            ],
          ),
        ),
        if (widget.error != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            widget.error!,
            style: OtlobType.meta.copyWith(color: OtlobColors.danger),
          ),
        ],
      ],
    );
  }
}
