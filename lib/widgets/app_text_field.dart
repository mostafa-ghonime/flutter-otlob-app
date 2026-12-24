import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/focus.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// Labelled text field with the password eye toggle from the design.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    required this.hint,
    this.controller,
    this.keyboardType,
    this.obscure = false,
    this.validator,
    this.textInputAction,
    this.onChanged,
    super.key,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscure;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;

  /// Lets a screen clear an error that came back from the server the moment
  /// the person edits the field it belongs to.
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.label,
          style: AppTextStyles.meta.copyWith(
            color: AppColors.primaryStrong,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 11),
        TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: _hidden,
          validator: widget.validator,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          style: AppTextStyles.body.copyWith(color: AppColors.ink),
          decoration: InputDecoration(
            hintText: widget.hint,
            isDense: true,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(OtlobRadius.md),
              borderSide: const BorderSide(color: AppColors.line),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(OtlobRadius.md),
              borderSide: const BorderSide(color: AppColors.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(OtlobRadius.md),
              borderSide: const BorderSide(
                color: OtlobFocus.ring,
                width: OtlobFocus.ringWidth,
              ),
            ),
            suffixIcon: widget.obscure
                ? FocusHalo(
                    shape: BoxShape.circle,
                    child: IconButton(
                      onPressed: () => setState(() => _hidden = !_hidden),
                      tooltip: _hidden ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 17,
                        color: AppColors.muted,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
