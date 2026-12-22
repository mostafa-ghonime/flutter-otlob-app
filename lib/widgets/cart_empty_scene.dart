import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The cart when it is empty: a place, not a report.
///
/// The empty cart is the one screen in the app with nothing to show, so it is
/// built out of the app's own material rather than out of a template: two
/// photographs of real dishes held at an angle like cards set down on a table,
/// a pane of glass laid over them with the cart's mark standing in it, and the
/// words on the surface in front. The layers arrive in order - the photographs
/// first, the glass settling over them, the words and then the button - on the
/// same curves and durations the rest of the app uses, and then they stop. An
/// empty state that keeps moving is a screen that cannot be read.
class CartEmptyScene extends StatefulWidget {
  const CartEmptyScene({
    required this.onBrowse,
    super.key,
  });

  final VoidCallback onBrowse;

  @override
  State<CartEmptyScene> createState() => _CartEmptySceneState();
}

class _CartEmptySceneState extends State<CartEmptyScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.page + AppMotion.base,
  );

  static const AssetImage _firstPhoto =
      AssetImage('assets/imagery/products/treated/smash-burger.jpg');
  static const AssetImage _secondPhoto =
      AssetImage('assets/imagery/products/treated/iced-caramel-latte.jpg');

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    // The photographs are decoded before the entrance starts. Without this the
    // first frames are two empty rounded rectangles while the bytes arrive,
    // which reads as a loading skeleton rather than as food being set down.
    // The bytes are fetched in the background; the entrance does not wait for
    // them, because waiting turns a slow network into a screen that shows
    // nothing and then everything at once. The cards are already food-coloured
    // when they arrive, and the photograph lands inside its card when it is
    // ready.
    unawaited(precacheImage(_firstPhoto, context));
    unawaited(precacheImage(_secondPhoto, context));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (AppMotion.reduced(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// One slice of the entrance: [start] to [end] of the controller, eased with
  /// the app's arriving curve.
  Animation<double> _slice(double start, double end) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: AppMotion.enter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> photos = _slice(0, 0.55);
    final Animation<double> second = _slice(0.12, 0.68);
    final Animation<double> glass = _slice(0.30, 0.86);
    final Animation<double> words = _slice(0.46, 1);
    final Animation<double> button = _slice(0.62, 1);

    return ClipRect(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.5),
            radius: 1.15,
            colors: <Color>[
              AppColors.primaryTint,
              Color.lerp(AppColors.primaryTint, AppColors.surface, 0.72)!,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // The picture block: two cards set down at angles, the glass
                  // pane laid across their lower half.
                  SizedBox(
                    height: 300,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        _photo(
                          progress: photos,
                          image: _firstPhoto,
                          size: const Size(176, 300),
                          angle: -0.15,
                          restAngle: -0.085,
                          offset: const Offset(-58, 0),
                          radius: 26,
                        ),
                        _photo(
                          progress: second,
                          image: _secondPhoto,
                          size: const Size(140, 244),
                          angle: 0.14,
                          restAngle: 0.075,
                          offset: const Offset(72, 40),
                          radius: 22,
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 182,
                          child: _fadeSlide(
                            progress: glass,
                            from: 26,
                            child: _GlassPane(
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 18, 20, 18),
                                child: Row(
                                  children: <Widget>[
                                    _mark(glass),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            'YOUR CART',
                                            style: AppTextStyles.label.copyWith(
                                              // Measured against the worst
                                              // pixel behind it, over the
                                              // burger: muted slate came out
                                              // at 4.0:1, this clears 4.5.
                                              color: AppColors.ink.withValues(
                                                alpha: 0.82,
                                              ),
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Nothing in it yet',
                                            style:
                                                AppTextStyles.cardTitle.copyWith(
                                              fontSize: 22,
                                              height: 1.15,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Clears the 40pt of photograph that runs below the pane.
                  const SizedBox(height: 56),
                  _fadeSlide(
                    progress: words,
                    from: 18,
                    child: Text(
                      'A coffee, a burger, something cold. Whatever you pick '
                      'lands here, and the kitchen sees it the moment you '
                      'order.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.muted,
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _fadeSlide(
                    progress: button,
                    from: 22,
                    child: PrimaryButton(
                      label: 'Browse the menu',
                      onPressed: widget.onBrowse,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A dish photograph set down at an angle: it arrives tilted further over
  /// and a little low, then settles flat, which is what makes it read as a card
  /// being put down rather than a picture appearing.
  Widget _photo({
    required Animation<double> progress,
    required ImageProvider image,
    required Size size,
    required double angle,
    required double restAngle,
    required Offset offset,
    required double radius,
  }) {
    return AnimatedBuilder(
      animation: progress,
      builder: (BuildContext context, Widget? child) {
        final double t = progress.value;
        return Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.center,
            child: Transform.translate(
              offset: offset + Offset(0, (1 - t) * 34),
              child: Transform.rotate(
                angle: restAngle + (angle - restAngle) * (1 - t),
                child: Opacity(
                  // Never from nothing: at zero the card is already half
                  // there, so the first frame is food rather than a grey
                  // rounded rectangle.
                  opacity: 0.55 + 0.45 * t.clamp(0.0, 1.0),
                  child: Container(
                    width: size.width,
                    height: size.height,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.ink.withValues(alpha: 0.18),
                          blurRadius: 26,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        // The card's own colour, under the photograph: while
                        // the bytes are in flight the card is still a warm
                        // surface rather than an empty grey rectangle.
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: <Color>[
                                Color(0xFFE8B98A),
                                Color(0xFFC98A4B),
                              ],
                            ),
                          ),
                        ),
                        Image(image: image, fit: BoxFit.cover),
                        // The card's own ink floor, so the picture is held the
                        // way every other photograph in the app is held.
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                AppColors.ink.withValues(alpha: 0.0),
                                AppColors.ink.withValues(alpha: 0.10),
                                AppColors.ink.withValues(alpha: 0.55),
                              ],
                              stops: const <double>[0.0, 0.62, 1.0],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _mark(Animation<double> progress) {
    return AnimatedBuilder(
      animation: progress,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOutBack.transform(progress.value.clamp(0.0, 1.0));
        return Transform.scale(
          scale: 0.6 + 0.4 * t,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              // Solid, so the disc is the same tint on every photograph
              // instead of picking up whatever is behind it.
              color: Color.lerp(AppColors.surface, AppColors.primary, 0.20),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: NavMark(
              kind: NavMarkKind.cart,
              filled: false,
              color: AppColors.ink,
              size: 58 * kMarkShare,
            ),
          ),
        );
      },
    );
  }

  Widget _fadeSlide({
    required Animation<double> progress,
    required double from,
    required Widget child,
  }) {
    return AnimatedBuilder(
      animation: progress,
      builder: (BuildContext context, Widget? inner) {
        final double t = progress.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * from),
            child: inner,
          ),
        );
      },
      child: child,
    );
  }
}

/// A pane of glass: a blurred, milky sheet with a bright rim, so what sits
/// behind it comes through as colour and the words on it stay readable.
class _GlassPane extends StatelessWidget {
  const _GlassPane({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: BoxDecoration(
            // A scrim, not a fill: strong where the disc and the words sit,
            // near-clear at the right edge. A uniform fill cannot promise a
            // legible line over photography - this can, because the strong end
            // is measured against the worst pixel behind it.
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: <Color>[
                Color.lerp(AppColors.surface, AppColors.primaryTint, 0.55)!
                    .withValues(alpha: 0.94),
                Color.lerp(AppColors.surface, AppColors.primaryTint, 0.55)!
                    .withValues(alpha: 0.86),
                Color.lerp(AppColors.surface, AppColors.primaryTint, 0.55)!
                    .withValues(alpha: 0.30),
              ],
              stops: const <double>[0.0, 0.52, 1.0],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.72),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.10),
                blurRadius: 30,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
