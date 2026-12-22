import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/app_photo.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_colors.dart';

/// The photograph of the item when there is one, and a designed state when
/// there is not.
///
/// A missing image is permanent reality, not a temporary gap: a store uploads
/// nothing, the network fails, a product is added before its picture. So the
/// absence is drawn rather than filled in: the same crop, the same radius, a
/// neutral surface and the monogram small and centred. It has to look
/// deliberate next to the ones that have photographs, and it must never print
/// the product's name again under the product's name.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    required this.icon,
    required this.tint,
    this.imageAsset,
    this.size = 56,
    this.radius = 14,
    super.key,
  });

  final IconData icon;
  final int tint;
  final String? imageAsset;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final asset = imageAsset;
    if (asset == null || asset.isEmpty) {
      return SizedBox(
        width: size,
        height: size,
        child: AbsentPhoto(radius: radius),
      );
    }
    // Photographs fill the tile; the drawn pictograms sit inside it.
    final isPictogram = asset.contains('/icons/');
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.tints[tint % AppColors.tints.length],
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: EdgeInsets.all(isPictogram ? size * 0.18 : 0),
        child: AppPhoto(
          asset: asset,
          width: size,
          height: size,
          fit: isPictogram ? BoxFit.contain : BoxFit.cover,
          // A file that fails to decode is the same state as a file that was
          // never there, and it gets the same answer.
          errorBuilder: (_, _, _) => SizedBox(
            width: size,
            height: size,
            child: AbsentPhoto(radius: radius),
          ),
        ),
      ),
    );
  }
}
