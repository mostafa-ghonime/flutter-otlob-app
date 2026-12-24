import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/absent_photo.dart';
import 'package:otlob_app/design_system/brand/app_photo.dart';

/// A dish's photograph, wherever it comes from.
///
/// The bundled catalogue carries files, and the API carries URLs. A screen
/// should not have to know which one it has: it asks for the picture of a
/// product and gets the same crop, the same fit and the same fallback either
/// way. An item with neither draws nothing rather than an empty box.
class CatalogPhoto extends StatelessWidget {
  const CatalogPhoto({
    this.asset,
    this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.placeholder,
    this.onError,
    super.key,
  });

  final String? asset;
  final String? url;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;

  /// What to draw while a network photograph is on its way. The bundled path
  /// needs none: it is decoded from the package and appears with the frame.
  final Widget? placeholder;

  /// What to draw when the catalogue's photograph cannot be loaded. A missing
  /// picture is a state, not an exception: the caller decides what absence
  /// looks like.
  final Widget? onError;

  @override
  Widget build(BuildContext context) {
    final file = asset;
    if (file != null && file.isNotEmpty) {
      return AppPhoto(
        asset: file,
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
      );
    }
    final address = url;
    if (address == null || address.isEmpty) {
      return const SizedBox.shrink();
    }
    return Image.network(
      address,
      fit: fit,
      alignment: alignment,
      width: width,
      height: height,
      // The catalogue's own photograph is not ours to guarantee: a broken or
      // missing one draws nothing, and the card's own tint stays behind it.
      // Absence is drawn, not left blank: the card keeps its shape and its
      // tint, and says "no picture" rather than showing an empty block.
      errorBuilder: (context, error, stack) =>
          onError ?? const AbsentPhoto(markFraction: 0.34),
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return placeholder ?? const AbsentPhoto(markFraction: 0.34);
      },
    );
  }
}
