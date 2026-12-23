import 'package:material_ui/material_ui.dart';

/// A three-dimensional icon on a pastel ground.
///
/// The app's line set ([OtlobIcon]) draws what the interface does; this draws
/// what a thing *is*, at the size a tile can hold. The renders are the Fluent
/// set, which is MIT licensed, free, and drawn on the same warm light as the
/// photographs so a tile and the room behind it belong together.
///
/// The files live in `assets/icons3d/` at 256 points and are drawn at 30 to 34,
/// so they stay sharp on a phone at 3x without shipping a 512 point set nobody
/// asks for.
class Icon3D extends StatelessWidget {
  const Icon3D(this.name, {this.size = 32, this.shadow = true, super.key});

  /// The file's name without its extension, in `assets/icons3d/`.
  final String name;

  final double size;

  /// A short, soft shadow under the object. It is what makes a render sit on a
  /// tile instead of floating over it, and it is off where the ground is
  /// already dark.
  final bool shadow;

  static const Map<String, String> _files = <String, String>{
    'receipt': 'assets/icons3d/receipt.png',
    'heart': 'assets/icons3d/heart.png',
    'pin': 'assets/icons3d/pin.png',
    'gear': 'assets/icons3d/gear.png',
    'help': 'assets/icons3d/help.png',
    'bag': 'assets/icons3d/bag.png',
    'star': 'assets/icons3d/star.png',
    'delivery': 'assets/icons3d/delivery.png',
    'package': 'assets/icons3d/package.png',
    'check': 'assets/icons3d/check.png',
    'cross': 'assets/icons3d/cross.png',
    'store': 'assets/icons3d/store.png',
    'cooking': 'assets/icons3d/cooking.png',
  };

  /// Decodes the whole set before a screen that shows it paints its rows.
  ///
  /// The first frame a render is asked for otherwise arrives a beat after the
  /// card it sits on, which reads as an icon popping in behind the text. Every
  /// file is a few tens of kilobytes and is kept by the image cache, so this
  /// costs one short read per launch and nothing per row.
  static Future<void> precacheAll(BuildContext context) async {
    await Future.wait(<Future<void>>[
      for (final path in _files.values)
        precacheImage(AssetImage(path), context),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final path = _files[name];
    if (path == null) {
      // A name that is not in the set is a mistake, not a runtime state: an
      // empty box the size of the icon shows it in a capture instead of
      // throwing on a screen somebody is looking at.
      return SizedBox.square(dimension: size);
    }
    final image = Image.asset(
      path,
      width: size,
      height: size,
      // Decoded once and kept: a tile that blinks as it scrolls back into view
      // is the same fault as a photograph that arrives late.
      gaplessPlayback: true,
    );
    if (!shadow) {
      return image;
    }
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            bottom: size * 0.02,
            child: Container(
              width: size * 0.62,
              height: size * 0.16,
              decoration: BoxDecoration(
                color: const Color(0xFF2A1A12).withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(size),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF2A1A12).withValues(alpha: 0.10),
                    blurRadius: size * 0.16,
                  ),
                ],
              ),
            ),
          ),
          image,
        ],
      ),
    );
  }
}
