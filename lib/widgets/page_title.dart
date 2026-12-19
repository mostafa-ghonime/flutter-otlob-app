import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/live_logo.dart';
import 'package:otlob_app/design_system/brand/logo.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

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
        // Every screen that names itself in the body carries the mark beside
        // that name, at the one size the system allows.
        const Padding(
          padding: EdgeInsets.only(top: 6, right: 8),
          child: LiveLogo(size: LogoSize.appBar),
        ),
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
        ?trailing,
      ],
    );
  }
}
