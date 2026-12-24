import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/card_meta.dart';
import 'package:otlob_app/widgets/catalog_photo.dart';

/// The one card on the home grid that gets the whole width.
///
/// A grid where every card is the same size is a table; one card at full width
/// gives the eye somewhere to land first and the rest of the grid a rhythm to
/// answer. The photograph is the reason it is large: it is the only thing on
/// this screen that can carry that much space.
///
/// It is the same card as the two-up ones below it, at a larger size: the same
/// brand tag on the photograph, the same price line, the same coral add button.
/// Only the measurements change, so the two sizes read as one system.
class HeroDishCard extends StatelessWidget {
  const HeroDishCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
    this.parallax = 0,
    this.onPhotoFailed,
    super.key,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  /// Told when the dish's photograph will not load, so the screen can put a
  /// dish whose picture does arrive in the loudest slot instead of leaving a
  /// full-width panel with nothing in it.
  final ValueChanged<String>? onPhotoFailed;

  /// How far the page has scrolled through this card, from 0 (untouched) to 1
  /// (a screen further down). The photograph travels a little against the
  /// scroll inside its own frame, which is what gives the card depth: the
  /// picture and the card are not one flat plane.
  final double parallax;

  @override
  Widget build(BuildContext context) {
    return FocusRing(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: OtlobColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.card),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              // Sixteen by nine: wide enough to read as a photograph rather
              // than a thumbnail, shallow enough that the words still fit on
              // the first screen.
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (product.imageAsset == null && product.pictureUrl == null)
                    NoPhotoSurface(category: product.category)
                  else
                    ClipRect(
                      child: Transform.translate(
                        offset: Offset(0, (parallax - 0.5) * 26),
                        child: Transform.scale(
                          scale: 1.14,
                          // The bundled catalogue carries a file and the shop
                          // carries a URL; the hero draws whichever the dish
                          // has, at the same crop.
                          child: CatalogPhoto(
                            asset: product.imageAsset,
                            url: product.pictureUrl,
                            onError: Builder(
                              builder: (context) {
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  onPhotoFailed?.call(product.id);
                                });
                                return NoPhotoSurface(category: product.category);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (product.imageAsset != null || product.pictureUrl != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: PhotoBrandTag(brand: product.brand, fontSize: 11),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                        ),
                        const SizedBox(height: 5),
                        PriceLine(
                          product: product,
                          figureSize: 19,
                          unitSize: 10.5,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: 'Add ${product.name} to cart',
                    child: FocusRing(
                      onTap: onAdd,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: OtlobColors.brand,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: OtlobColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
