import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/mg_chip.dart';
import 'package:otlob_app/theme/app_colors.dart';

/// One fact about the restaurant, in the app's one pill.
///
/// It was its own container with its own padding and its own icon size, which
/// is how a chip ends up looking like a different species on each screen. It
/// is [MgChip] now, so it matches the filters, the categories and the brand
/// tags exactly.
class FactChip extends StatelessWidget {
  const FactChip({required this.icon, required this.text, this.small = false});

  final IconData icon;
  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return MgChip(
      label: text,
      icon: icon,
      fontSize: small ? 10 : 11.5,
      iconColor: small ? AppColors.success : AppColors.muted,
      expand: true,
    );
  }
}
