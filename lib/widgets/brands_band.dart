import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/brand/stage_photo.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The brands, as a band that never stands still.
///
/// The categories rail is a row you move: it answers your finger, it opens a
/// category, it has a beginning and an end. The brands are the opposite
/// behaviour on purpose - a band that drifts on its own at a constant speed,
/// wrapping without a seam, with a light travelling across the tiles. Two rows
/// of the same kind of object, doing two different things, is the point: a
/// screen where everything drifts is noise, and a screen where nothing does is
/// a table.
///
/// It holds still under a finger or a pointer, so a tap never lands on a tile
/// that moved out from under it.
/// One turn of the band. Slow enough that a tile crosses the screen in about
/// the time a person spends on the section, and fast enough to read as alive.
const Duration kBrandsBandPeriod = Duration(seconds: 24);

class BrandsBand extends StatefulWidget {
  const BrandsBand({required this.onTap, super.key});

  final void Function(Brand brand) onTap;

  /// The tile's own measurements. Fixed, because the band's wrap arithmetic is
  /// built on them.
  static const double tileWidth = 116;
  static const double tileHeight = 132;
  static const double gap = 12;

  @override
  State<BrandsBand> createState() => _BrandsBandState();
}

class _BrandsBandState extends State<BrandsBand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: kBrandsBandPeriod,
  );

  bool _held = false;

  /// The band only runs when motion is allowed. Under reduced motion it is a
  /// row of tiles at rest, which is also what lets a test settle: a controller
  /// repeating in initState never stops ticking, so pumpAndSettle would wait
  /// for a frame that never comes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating && !_held) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  void _hold() {
    if (_held) {
      return;
    }
    _held = true;
    _drift.stop();
  }

  void _release() {
    if (!_held) {
      return;
    }
    _held = false;
    if (!AppMotion.reduced(context)) {
      _drift.repeat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Brand> brands = Catalog.brands;
    if (brands.isEmpty) {
      return const SizedBox.shrink();
    }
    final double step = BrandsBand.tileWidth + BrandsBand.gap;
    final double span = step * brands.length;
    final bool still = AppMotion.reduced(context);

    // Three copies, so the strip is always wider than the screen and the wrap
    // happens off screen where it cannot be seen.
    final List<Brand> strip = <Brand>[...brands, ...brands, ...brands];

    return SizedBox(
      height: BrandsBand.tileHeight + 4,
      child: MouseRegion(
        onEnter: (_) => _hold(),
        onExit: (_) => _release(),
        child: Listener(
          onPointerDown: (_) => _hold(),
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: ClipRect(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                final double screen = box.maxWidth;
                return Stack(
                  children: <Widget>[
                    AnimatedBuilder(
                      animation: _drift,
                      builder: (BuildContext context, Widget? _) {
                        final double travelled = still
                            ? 0
                            : (_drift.value * span) % span;
                        return Transform.translate(
                          offset: Offset(-travelled, 0),
                          child: OverflowBox(
                            alignment: Alignment.centerLeft,
                            maxWidth: double.infinity,
                            child: Row(
                              children: <Widget>[
                                for (int i = 0; i < strip.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      right: BrandsBand.gap,
                                    ),
                                    child: _BrandTile(
                                      brand: strip[i],
                                      onTap: () => widget.onTap(strip[i]),
                                      focus: _focusOf(i, travelled, screen),
                                      parallax: travelled,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    // The light that crosses the band: slow, wide, and gone
                    // before it reaches the edge, so it reads as a reflection
                    // travelling over glass rather than a stripe.
                    if (!still)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _drift,
                            builder: (BuildContext context, Widget? child) {
                              return FractionalTranslation(
                                translation: Offset(
                                  -1 + 2 * ((_drift.value * 1.6) % 1),
                                  0,
                                ),
                                child: child,
                              );
                            },
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 120,
                                height: BrandsBand.tileHeight,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: <Color>[
                                        Colors.white.withValues(alpha: 0),
                                        Colors.white.withValues(alpha: 0.22),
                                        Colors.white.withValues(alpha: 0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    // The band never has an end on screen, so both edges
                    // dissolve into the page: a tile leaving the band is a wash
                    // rather than a word cut in half at the glass.
                    const _BandEdge(alignment: Alignment.centerLeft),
                    const _BandEdge(alignment: Alignment.centerRight),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// How close a tile is to the middle of the band, from 0 at the edges to 1
  /// under the reader's eye. This is what gives the band a focus.
  double _focusOf(int index, double travelled, double screen) {
    final double centre =
        index * (BrandsBand.tileWidth + BrandsBand.gap) -
        travelled +
        BrandsBand.tileWidth / 2;
    final double distance = (centre - screen / 2).abs();
    return (1 - distance / (screen * 0.62)).clamp(0.0, 1.0);
  }
}

/// The brand's own colour, as the tile's material.
///
/// A brand is known by its colour before its name, so the tile is made of that
/// colour rather than a pastel drawn from the app's tint set. Where the colour
/// is too dark or too loud to sit in a warm page, the surface is derived from
/// it: the tile is the colour at 12% over paper, the object keeps the colour
/// itself, and the name is the colour taken down to a readable ink.
const Map<String, Color> _brandInk = <String, Color>{
  'starbucks': Color(0xFF1E6B4F),
  'costa': Color(0xFF9B2C46),
  'cilantro': Color(0xFFB7791F),
  'default': Color(0xFF6B5B4A),
};

class _BrandTile extends StatelessWidget {
  const _BrandTile({
    required this.brand,
    required this.onTap,
    this.focus = 0,
    this.parallax = 0,
  });

  final Brand brand;
  final VoidCallback onTap;

  /// How close this tile is to the middle of the band, from 0 at the edge to 1
  /// under the reader's eye. The band has a focus instead of being a conveyor
  /// of equals.
  final double focus;

  /// How far the band has carried this tile, so the object can lag behind it.
  final double parallax;

  @override
  Widget build(BuildContext context) {
    final Color ink = _brandInk[brand.id] ?? _brandInk['default']!;
    // A mark is a mark at 40 to 50 points; at 81 the drawing shows its
    // shortcuts and the bread reads as a covered dish. A tile this size
    // carries the brand's own photograph, and a brand with no photographed
    // dish keeps its mark.
    final String? photo = StagePhoto.forBrand(brand.name);
    final Color surface = Color.lerp(AppColors.surfaceAlt, ink, 0.12)!;
    final Color deep = Color.lerp(AppColors.surfaceAlt, ink, 0.24)!;
    final double lift = 1 + 0.045 * focus;

    return Transform.scale(
      scale: lift,
      child: FocusRing(
        onTap: onTap,
        child: Container(
          width: BrandsBand.tileWidth,
          height: BrandsBand.tileHeight,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[surface, deep],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55 + 0.35 * focus),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.06 + 0.06 * focus),
                blurRadius: 14 + 10 * focus,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              if (photo != null) ...<Widget>[
                Positioned.fill(
                  child: Image.asset(
                    photo,
                    fit: BoxFit.cover,
                    // The tile is 116 wide. Decoding the source at 1200 for
                    // that is 5.76MB of bitmap where 0.5MB does the same job,
                    // and a band of tiles is three of them at once.
                    cacheWidth: (BrandsBand.tileWidth *
                            MediaQuery.devicePixelRatioOf(context))
                        .round(),
                  ),
                ),
                // The ink floor: strong under the name, clear by the top so
                // the photograph is still a photograph.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        // The floor is the app's ink, not the brand's: a
                        // brand ink can be light enough that white type on
                        // it lands at 3.6 to 1 over a pale photograph.
                        colors: <Color>[
                          AppColors.ink.withValues(alpha: 0.94),
                          AppColors.ink.withValues(alpha: 0.46),
                          AppColors.ink.withValues(alpha: 0),
                        ],
                        stops: const <double>[0, 0.42, 0.80],
                      ),
                    ),
                  ),
                ),
              ],
              if (photo == null) ...<Widget>[
              // The tile is a stage: a soft pool of light where the object
              // stands, brightest under the eye.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 84,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, 0.55),
                      radius: 0.9,
                      colors: <Color>[
                        Colors.white.withValues(alpha: 0.30 + 0.30 * focus),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              // The object, lagging behind the tile it sits on, with the
              // shadow that seats it on the tile's floor. Without it the
              // picture floats in the middle of a coloured panel.
              Positioned(
                left: 0,
                right: 0,
                top: 14,
                child: Transform.translate(
                  offset: Offset(-parallax * 0.35, 0),
                  child: Center(
                    child: SizedBox(
                      // The mark takes 0.70 of the tile's width, the same
                      // share the rail's tiles give theirs: the picture is the
                      // tile's subject, not a badge in its corner.
                      width: BrandsBand.tileWidth * kMarkShare,
                      height: BrandsBand.tileWidth * kMarkShare + 4,
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          Positioned(
                            bottom: 2,
                            child: Container(
                              width: BrandsBand.tileWidth * 0.30,
                              height: 7,
                              decoration: BoxDecoration(
                                color: ink.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: ink.withValues(alpha: 0.12),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          _BrandObject(brand: brand, color: ink),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              ],
              // The name lives inside the tile, in the app's own type.
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Text(
                  brand.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    // One weight for a name on a card, whatever the card is:
                    // 13 at w700 with the tracking pulled in, so the word
                    // reads as a title rather than as set text.
                    fontSize: 13,
                    height: 1.1,
                    letterSpacing: -0.1,
                    color: photo == null ? ink : OtlobColors.cream,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The brand's object, from the app's rendered set. A brand with no object of
/// its own borrows the one that matches what it sells rather than showing a
/// logo we have no right to draw.
class _BrandObject extends StatelessWidget {
  const _BrandObject({required this.brand, required this.color});

  final Brand brand;

  /// The brand's ink, the colour its name is set in, so the drawn mark belongs
  /// to the tile rather than sitting on it in a colour from another place.
  final Color color;

  @override
  Widget build(BuildContext context) {
    // The mark is the picture, in the brand's own ink, in the 72pt square the
    // stage gives it: a mark that is the only picture takes 0.70 of its stage,
    // the same share the empty-state stage uses, so it fills the tile the way
    // the rest of the app's marks do instead of sitting small in the middle.
    final double side = BrandsBand.tileWidth * kMarkShare;
    return SizedBox(
      width: side,
      height: side,
      child: Center(
        child: CategoryGlyph(
          id: _glyphFor(brand),
          size: side,
          color: color,
        ),
      ),
    );
  }

  /// The drawn mark a brand is shown by: the thing it sells, in the app's
  /// glyph hand. A bakery gets the cake, a coffee house the cup.
  static String _glyphFor(Brand brand) => switch (brand.id) {
    'starbucks' => 'latte',
    'costa' => 'frappuccino',
    'cilantro' => 'cake',
    _ => 'mocha',
  };
}

/// One end of the band, fading into the page it sits on.
class _BandEdge extends StatelessWidget {
  const _BandEdge({required this.alignment});

  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final bool left = alignment == Alignment.centerLeft;
    return Positioned(
      top: 0,
      bottom: 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      width: 52,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: left ? Alignment.centerLeft : Alignment.centerRight,
              end: left ? Alignment.centerRight : Alignment.centerLeft,
              colors: <Color>[
                AppColors.surfaceAlt,
                AppColors.surfaceAlt.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
