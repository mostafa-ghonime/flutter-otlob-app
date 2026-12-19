import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/type_scale.dart';

/// Applies the app's rule for how far a display line or a control label
/// scales, from [OtlobType.maxLabelScale].
///
/// Wrap a headline, a section heading, a chip label or a button caption in
/// this. Prose is left alone: a paragraph scales all the way, because a
/// paragraph is what the setting is for.
class LabelType extends StatelessWidget {
  const LabelType({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: OtlobType.maxLabelScale,
      child: child,
    );
  }
}
