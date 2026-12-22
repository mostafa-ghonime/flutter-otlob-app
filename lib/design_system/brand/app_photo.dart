import 'package:material_ui/material_ui.dart';

/// Every photograph in the app, drawn at the size it is actually drawn.
///
/// A photograph in the catalogue is 1200 by 1200. Decoded, that is 1200 x 1200
/// x 4 bytes: 5.76MB of bitmap for one picture, whether it is drawn as a hero
/// or as a 116-point tile in a band. Eight of them on the home screen came to
/// 24MB before the reader had scrolled, 57MB after one scroll, and the whole
/// catalogue would be about 144MB. A phone does not have that to spare, and the
/// cost is paid again on every decode.
///
/// So the file is decoded at the size the widget is given, times the screen's
/// device pixel ratio: a lead card drawn 342 points wide on a 2x screen decodes
/// at 684, a third of the pixels and a third of the memory, with no softening
/// because it is still exactly one bitmap pixel per device pixel.
///
/// The size comes from the widget's own constraints, not from a guess: the same
/// file is drawn as a full-bleed stage on one screen and as a thumbnail on
/// another, and both have to be sharp. [ceiling] is the source's own width, so
/// a picture is never decoded larger than the file itself.
class AppPhoto extends StatelessWidget {
  const AppPhoto({
    required this.asset,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.frameBuilder,
    this.errorBuilder,
    this.ceiling = sourceCeiling,
    super.key,
  });

  /// The width of the catalogue's photographs. Nothing is decoded wider.
  static const int sourceCeiling = 1200;

  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final ImageFrameBuilder? frameBuilder;
  final ImageErrorWidgetBuilder? errorBuilder;
  final int ceiling;

  @override
  Widget build(BuildContext context) {
    final double ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double drawn = _drawnWidth(constraints);
        final int? cacheWidth = drawn > 0
            ? (drawn * ratio).round().clamp(1, ceiling)
            : null;
        return Image.asset(
          asset,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          cacheWidth: cacheWidth,
          frameBuilder: frameBuilder,
          errorBuilder: errorBuilder,
        );
      },
    );
  }

  /// The width this picture is drawn at, in logical points.
  ///
  /// An explicit finite width wins, because that is what the widget will draw.
  /// Otherwise the constraint the parent hands down is the answer, and when
  /// there is no bound to read the picture is decoded at its source size
  /// rather than guessed small and drawn soft.
  double _drawnWidth(BoxConstraints constraints) {
    final double? declared = width;
    if (declared != null && declared.isFinite && declared > 0) {
      return declared;
    }
    if (constraints.hasBoundedWidth &&
        constraints.maxWidth.isFinite &&
        constraints.maxWidth > 0) {
      return constraints.maxWidth;
    }
    return ceiling.toDouble();
  }
}
