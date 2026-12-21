import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/category_object.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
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
            child: Stack(
              children: <Widget>[
                AnimatedBuilder(
                  animation: _drift,
                  builder: (BuildContext context, Widget? child) {
                    final double travelled = still
                        ? 0
                        : (_drift.value * span) % span;
                    return Transform.translate(
                      offset: Offset(-travelled, 0),
                      child: child,
                    );
                  },
                  // The strip is wider than the screen by design, so it gets
                  // the width it asks for rather than being squeezed into the
                  // frame's.
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    maxWidth: double.infinity,
                    child: Row(
                      children: <Widget>[
                        for (final Brand brand in strip)
                          Padding(
                            padding: const EdgeInsets.only(
                              right: BrandsBand.gap,
                            ),
                            child: _BrandTile(
                              brand: brand,
                              onTap: () => widget.onTap(brand),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // The light that crosses the band: slow, wide, and gone before
                // it reaches the edge, so it reads as a reflection travelling
                // over glass rather than a stripe.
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
                // The band never has an end on screen, so both edges dissolve
                // into the page: a tile leaving the band is a wash rather than
                // a word cut in half at the glass.
                const _BandEdge(alignment: Alignment.centerLeft),
                const _BandEdge(alignment: Alignment.centerRight),
              ],
            ),
          ),
        ),
      ),
    );
  }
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

class _BrandTile extends StatelessWidget {
  const _BrandTile({required this.brand, required this.onTap});

  final Brand brand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color wash = AppColors.tints[brand.tint % AppColors.tints.length];
    return FocusRing(
      onTap: onTap,
      child: Container(
        width: BrandsBand.tileWidth,
        height: BrandsBand.tileHeight,
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[wash, Color.lerp(wash, AppColors.surface, 0.5)!],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.surface.withValues(alpha: 0.8)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Center(
                child: SizedBox(
                  height: 66,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      // The object stands on something: a soft contact shadow
                      // under it is what makes it sit on the tile instead of
                      // floating over it.
                      Positioned(
                        bottom: 2,
                        child: Container(
                          width: 46,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.ink.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: AppColors.ink.withValues(alpha: 0.10),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Image.asset(
                        _objectFor(brand),
                        height: 60,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              brand.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.cardTitle.copyWith(fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }

  /// One rendered object per brand, from the same set as the categories, so the
  /// two rows are the same family of objects. A brand with no object of its own
  /// borrows the one that matches what it sells rather than showing a logo we
  /// have no right to draw.
  static String _objectFor(Brand brand) {
    final String? known = CategoryObject.assetFor(brand.id);
    if (known != null) {
      return known;
    }
    switch (brand.id) {
      case 'starbucks':
        return CategoryObject.assetFor('latte')!;
      case 'costa':
        return CategoryObject.assetFor('frappuccino')!;
      case 'cilantro':
        return 'assets/imagery/icons3d/croissant_3d.png';
      default:
        return CategoryObject.assetFor('mocha')!;
    }
  }
}
