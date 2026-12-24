import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/motion/photo_hero.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/card_meta.dart';
import 'package:otlob_app/widgets/cart_flight.dart';
import 'package:otlob_app/widgets/catalog_photo.dart';
import 'package:otlob_app/widgets/press_scale.dart';

/// The two column grid card, drawn the way the frames draw it: the photograph
/// fills the top of the card edge to edge with the label chip sitting on it,
/// then the brand line, the name, and the price with the add button.
class ProductCard extends StatefulWidget {
  const ProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
    this.onFavourite,
    this.isFavourite = false,
    super.key,
  });

  /// The heart, when the screen that draws this card has somewhere to keep a
  /// save. Null draws no heart at all: a control that silently stores nothing
  /// is worse than no control.
  final VoidCallback? onFavourite;
  final bool isFavourite;

  /// The height a card needs at the current text size.
  ///
  /// The card's words are set in the app's type and must not be shrunk to fit a
  /// box, so the box follows the text instead: at the default size this is the
  /// frame's own height, and at 200% it grows by what the words need.
  static double heightFor(BuildContext context, {required double base}) {
    final scale = MediaQuery.textScalerOf(context).scale(14);
    return base + (scale - 14) * 11;
  }

  /// How many cards fit across at this text size.
  ///
  /// Two columns are right at the frame's own type. At a large accessibility
  /// size a half-width card cannot hold a two-line dish name and its price
  /// without clipping, so the grid becomes one column: the same composition,
  /// reflowed, rather than smaller words in a fixed box.
  static int columnsFor(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) > 18 ? 1 : 2;

  /// The width a card is drawn at in the two-column grid: the screen less the
  /// page's own margins, split across the columns. One place, so a screen that
  /// warms a photograph before painting it asks for the same size the card
  /// will.
  static double widthFor(BuildContext context) =>
      (MediaQuery.sizeOf(context).width - 52) / columnsFor(context);

  final Product product;
  final VoidCallback onTap;

  /// Returns whether the dish actually reached the cart, so the card only
  /// throws something to the bar when there is something to land.
  final Future<bool> Function() onAdd;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  /// Ticks on every add, so the price and the button answer the same finger
  /// in one movement instead of the button alone acknowledging it.
  bool _bumped = false;

  /// Whether the dish's photograph failed to arrive.
  ///
  /// A picture that will not load leaves the card in the same state as a dish
  /// the catalogue never photographed: the wash and the drawing, with the type
  /// in ink. Without this the card would keep the ink floor that exists to
  /// carry white type over a picture, and the two kinds of "no picture" would
  /// look like two different designs.
  bool _photoFailed = false;

  void _press() {
    // A card that only changes colour under a finger is half an answer. The
    // haptic is the other half, and it is the cheapest one to give.
    unawaited(HapticFeedback.lightImpact());
    widget.onTap();
  }

  /// Where the add control is, so the thing that flies to the cart leaves from
  /// the button the reader actually pressed.
  final GlobalKey _addKey = GlobalKey();

  Future<void> _add() async {
    final added = await widget.onAdd();
    if (!mounted) {
      return;
    }
    setState(() => _bumped = true);
    Future<void>.delayed(const Duration(milliseconds: 140), () {
      if (mounted) {
        setState(() => _bumped = false);
      }
    });
    if (!added) {
      return;
    }
    final box =
        _addKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) {
      return;
    }
    unawaited(
      CartFlight.launch(
        context,
        from: box.localToGlobal(box.size.center(Offset.zero)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    // A dish with no photograph is a card of its own, not a card with a hole in
    // it. It keeps the radius, the shadows and the controls, and the picture's
    // place is taken by the brand's own wash and the category's drawing, so it
    // reads as the same family rather than a lesser version.
    final hasPhoto =
        (product.imageAsset != null || product.pictureUrl != null) &&
        !_photoFailed;
    final typeColor = hasPhoto ? Colors.white : AppColors.ink;
    return PressScale(
      onTap: _press,
      scale: 0.965,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          // A card is a surface with weight, not a white rectangle with a
          // line round it: a paper-to-white gradient under three shadows of
          // different reach, which is what makes it sit above the page.
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[AppColors.surface, AppColors.surfaceAlt],
          ),
          borderRadius: BorderRadius.circular(OtlobRadius.xl),
          border: Border.all(color: AppColors.line.withValues(alpha: 0.85)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.06),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.04),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // The photograph is the card, not a banner on top of one: it fills
            // the whole surface and the type sits on it. That is the strongest
            // thing a food card can do, because the dish is the thing being
            // chosen.
            if (hasPhoto)
              PhotoHero(
                tag: 'product-image-${product.id}',
                child: _ParallaxPhoto(
                  // The bundled catalogue carries a file and the API carries a
                  // URL; the card takes whichever the dish has and draws the
                  // same crop either way.
                  child: CatalogPhoto(
                    asset: product.imageAsset,
                    url: product.pictureUrl,
                    // While the photograph is on its way the card keeps its
                    // shape: a soft surface under reduced motion, the sweep
                    // otherwise. An empty box is a hole, not a wait.
                    placeholder: AppMotion.reduced(context)
                        ? const ColoredBox(color: AppColors.surfaceSoft)
                        : const _PhotoSweep(),
                    onError: Builder(
                      builder: (context) {
                        if (!_photoFailed) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && !_photoFailed) {
                              setState(() => _photoFailed = true);
                            }
                          });
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              )
            else
              NoPhotoSurface(category: product.category),
            // Ink rising from the bottom edge, so the words hold on a bright
            // plate as well as a dark one without dimming the whole picture.
            // The wash card has no photograph to sit on, so it has no floor:
            // ink on cream needs nothing under it.
            if (hasPhoto) ...<Widget>[
              // A wash over the whole picture, so the card's colour belongs to
              // the ink whatever the photograph is doing.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: <Color>[
                      Color(0x8C0A192F),
                      Color(0x000A192F),
                    ],
                    stops: <double>[0, 0.55],
                  ),
                ),
              ),
              // And a shelf under the words: deep where the type stands, gone
              // by the middle of the card. Two layers instead of one long
              // fade, because a single gradient dark enough for the type
              // greys out half the photograph.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: <Color>[
                      Color(0xF20A192F),
                      Color(0xC40A192F),
                      Color(0x000A192F),
                    ],
                    stops: <double>[0, 0.34, 0.62],
                  ),
                ),
              ),
            ],
            // The heart sits where the restaurant card's does, so a save feels
            // the same wherever it is made.
            if (widget.onFavourite != null)
              Positioned(
                top: 10,
                right: 10,
                child: PressScale(
                  onTap: widget.onFavourite,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.94),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.isFavourite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 17,
                      color: widget.isFavourite
                          ? AppColors.primary
                          : AppColors.ink,
                    ),
                  ),
                ),
              ),
            // The top rim catches the light: a hair of white inside the corner,
            // fading out by a third of the way down. It is what makes the card
            // read as an object with a thickness rather than a printed panel.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 64,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.white.withValues(alpha: hasPhoto ? 0.16 : 0.42),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // A grain over the surface, faint enough that it is felt rather
            // than seen: it keeps a large flat area from looking like plastic.
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: hasPhoto ? 0.05 : 0.09,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/imagery/grain.png'),
                        repeat: ImageRepeat.repeat,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // A hairline inside the corner: on a bright plate the photograph
            // ran straight into the paper behind the card and the corner
            // dissolved. This is the card's own edge, drawn on the picture.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(OtlobRadius.xl),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: hasPhoto ? 0.10 : 0),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: PhotoBrandTag(brand: product.brand),
            ),
            Positioned(
              left: 13,
              right: 13,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // The brand is the tag on the photograph, once. A second
                  // line of small caps under it said the same word twice on
                  // the same card, which is a label with no job.
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 16.5,
                      height: 1.16,
                      letterSpacing: -0.2,
                      fontWeight: FontWeight.w700,
                      color: typeColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedScale(
                    scale: _bumped ? 1.05 : 1,
                    duration: AppMotion.fast,
                    curve: AppMotion.press,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: PriceLine(
                            product: product,
                            figureSize: 18,
                            unitSize: 10,
                            color: typeColor,
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: 'Add ${product.name} to cart',
                          child: PressScale(
                            onTap: _add,
                            scale: 0.88,
                            child: Container(
                              key: _addKey,
                              width: 31,
                              height: 31,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                // A hair of light on the rim and a coral shadow
                                // under it: the control is a pressed button on
                                // the card, not a dot printed on it.
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  width: 1,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.30,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                  BoxShadow(
                                    color: AppColors.ink.withValues(alpha: 0.16),
                                    blurRadius: 3,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                // Ink on coral is 6.38:1; white on coral is
                                // 2.76:1 and was the only place in the app
                                // still drawing a white control on the brand
                                // colour.
                                Icons.add_rounded,
                                size: 18,
                                color: AppColors.ink,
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
          ],
        ),
      ),
    );
  }
}

/// The tinted fallback for an item the design has no photograph for.

/// The card's photograph, moving a little against the scroll.
///
/// A picture that is pinned to its frame reads as a sticker on the card. One
/// that drifts by a few points as the card crosses the screen reads as a window
/// into the dish: the card and the picture are two planes at different depths.
/// The travel is small on purpose - it should be felt while scrolling and not
/// noticed when the page is still.
class _ParallaxPhoto extends StatefulWidget {
  const _ParallaxPhoto({required this.child});

  final Widget child;

  @override
  State<_ParallaxPhoto> createState() => _ParallaxPhotoState();
}

class _ParallaxPhotoState extends State<_ParallaxPhoto> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position = Scrollable.maybeOf(context)?.position;
  }

  @override
  Widget build(BuildContext context) {
    final position = _position;
    if (position == null || AppMotion.reduced(context)) {
      return ClipRect(child: Transform.scale(scale: 1.04, child: widget.child));
    }
    // The picture drifts against the scroll rather than being pinned to its
    // frame. Driving the transform straight from the scroll position means one
    // small rebuild per card per frame and no state of its own, which is what
    // keeps a grid of these at frame time on a mid-range phone.
    return ClipRect(
      child: AnimatedBuilder(
        animation: position,
        builder: (context, child) {
          final phase = (position.pixels % 44) / 44;
          return Transform.translate(
            offset: Offset(0, (phase - 0.5) * 14),
            child: Transform.scale(scale: 1.06, child: child),
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// The sweep the card shows while its photograph is on its way.
///
/// It runs three passes and then holds a flat tone. A shimmer that repeats
/// for ever is a card that never admits the picture is not coming, and it also
/// never lets a frame loop settle, so a test that renders a card waits on a
/// sweep that has no end.
class _PhotoSweep extends StatefulWidget {
  const _PhotoSweep();

  @override
  State<_PhotoSweep> createState() => _PhotoSweepState();
}

class _PhotoSweepState extends State<_PhotoSweep>
    with SingleTickerProviderStateMixin {
  static const int _passes = 3;

  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400 * _passes),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      return;
    }
    if (!_sweep.isAnimating && !_sweep.isCompleted) {
      _sweep.forward();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _sweep,
      builder: (context, child) {
        final phase = (_sweep.value * _passes) % 1;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * phase - 0.6, -0.4),
              end: Alignment(-1 + 2 * phase + 0.6, 0.4),
              colors: const <Color>[
                AppColors.surfaceAlt,
                AppColors.surface,
                AppColors.surfaceAlt,
              ],
              stops: const <double>[0, 0.5, 1],
            ),
          ),
          child: child,
        );
      },
      child: const SizedBox.expand(),
    );
  }
}
