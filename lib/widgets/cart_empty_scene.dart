import 'dart:async';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/scene/scene_material.dart';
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
                          child: SceneArrival(
                            progress: glass,
                            from: 26,
                            child: SceneGlass(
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
                  SceneArrival(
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
                  SceneArrival(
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

  /// A dish photograph set down at an angle: the shared card, placed where
  /// this composition wants it.
  Widget _photo({
    required Animation<double> progress,
    required ImageProvider image,
    required Size size,
    required double angle,
    required double restAngle,
    required Offset offset,
    required double radius,
  }) {
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      bottom: 0,
      child: Align(
        alignment: Alignment.center,
        child: ScenePhotoCard(
          image: image,
          size: size,
          radius: radius,
          progress: progress,
          angle: angle,
          restAngle: restAngle,
          offset: offset,
        ),
      ),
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

}
