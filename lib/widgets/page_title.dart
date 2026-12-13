import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

class PageTitle extends StatelessWidget {
  const PageTitle({
    required this.title,
    this.subtitle,
    this.trailing,
    this.style,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// The frame's own title style, when it differs from the screen default.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: style ?? AppTextStyles.screenTitle),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 3),
                Text(subtitle!, style: AppTextStyles.meta),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
