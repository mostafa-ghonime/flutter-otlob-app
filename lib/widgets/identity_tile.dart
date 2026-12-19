import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// A name's own mark: its first letter on a tint that belongs to the name.
///
/// Used wherever the app lists somebody else's business. The app's own mark is
/// reserved for places the app is speaking, because a column of identical
/// monograms down a list of restaurants reads as a broken image rather than as
/// a brand, and two different places must never land on the same tile.
class IdentityTile extends StatelessWidget {
  const IdentityTile({
    required this.name,
    this.size = 52,
    this.radius = 12,
    this.fontSize = 20,
    super.key,
  });

  final String name;
  final double size;
  final double radius;
  final double fontSize;

  /// A stable tint per name, so the colour survives a relaunch and two names
  /// only collide when the palette itself runs out.
  static Color tintFor(String name) {
    int hash = 0;
    for (final int unit in name.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return AppColors.tints[hash % AppColors.tints.length];
  }

  static String initialOf(String name) =>
      name.isEmpty ? '?' : name.characters.first.toUpperCase();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tintFor(name),
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        initialOf(name),
        style: AppTextStyles.cardTitle.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
