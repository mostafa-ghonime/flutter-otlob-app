import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/scene/scene_material.dart';

/// Favourites when nothing has been kept yet.
///
/// A third arrangement of the same material, because the cart and the orders
/// screens already hold the first two: this one is a hand of cards. Three dish
/// photographs are fanned out as if they had been dealt - the middle one square
/// to the reader, the other two turned away - and the kept heart is stamped on
/// the front card, so the screen shows the gesture the reader has not made yet.
/// No glass and no paper: a fan of photographs on the page is its own object,
/// and putting a pane over it would have made it the cart again.
class FavouritesEmptyScene extends StatefulWidget {
  const FavouritesEmptyScene({required this.onBrowse, super.key});

  final VoidCallback onBrowse;

  @override
  State<FavouritesEmptyScene> createState() => _FavouritesEmptySceneState();
}

class _FavouritesEmptySceneState extends State<FavouritesEmptyScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.page + AppMotion.base,
  );

  static const AssetImage _left =
      AssetImage('assets/imagery/products/treated/margherita-pizza.jpg');
  // A warm dish in front: the fan's job is to look like food worth keeping,
  // and a plate on a grey surface was the only cold thing on the screen.
  static const AssetImage _middle =
      AssetImage('assets/imagery/products/treated/macchiato.jpg');
  static const AssetImage _right =
      AssetImage('assets/imagery/products/treated/iced-caramel-latte.jpg');

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    unawaited(precacheImage(_left, context));
    unawaited(precacheImage(_middle, context));
    unawaited(precacheImage(_right, context));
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

  Animation<double> _slice(double start, double end) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: AppMotion.enter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> left = _slice(0, 0.55);
    final Animation<double> middle = _slice(0.10, 0.68);
    final Animation<double> right = _slice(0.20, 0.78);
    final Animation<double> words = _slice(0.46, 1);
    final Animation<double> button = _slice(0.60, 1);

    return ClipRect(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.35),
            radius: 1.2,
            colors: <Color>[Color(0xFFFFF1F4), AppColors.surfaceAlt],
          ),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            // Centred in the height the page gives it: the column fills that
            // height and centres its children, so the cream above the fan and
            // the cream under the button are equal by construction rather than
            // by a measured offset. A reader with large text gets the same
            // composition in a scroll view, because a fixed height would clip
            // it.
            final bool bounded = constraints.hasBoundedHeight;
            final bool centred =
                bounded && MediaQuery.textScalerOf(context).scale(1) <= 1.3;

            // The block's layout box carries about 32 of height that paints
            // nothing below the button's face (its focus ring and line box).
            // Reserving the same 32 above puts the ink, not the box, in the
            // middle of the page: measured on the render, the cream above the
            // fan and under the button came out 116 and 148 without it.
            final Widget block = Padding(
              padding: EdgeInsets.only(top: centred ? 32 : 0),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment:
                  centred ? MainAxisAlignment.center : MainAxisAlignment.start,
              mainAxisSize: centred ? MainAxisSize.max : MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  height: 322,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: <Widget>[
                      Positioned(
                        top: 34,
                        child: ScenePhotoCard(
                          image: _left,
                          size: const Size(196, 256),
                          radius: 24,
                          progress: left,
                          angle: -0.34,
                          restAngle: -0.21,
                          offset: const Offset(-94, 8),
                        ),
                      ),
                      Positioned(
                        top: 34,
                        child: ScenePhotoCard(
                          image: _right,
                          size: const Size(196, 256),
                          radius: 24,
                          progress: right,
                          angle: 0.34,
                          restAngle: 0.21,
                          offset: const Offset(94, 8),
                        ),
                      ),
                      Positioned(
                        top: 6,
                        child: _Stamped(
                          progress: middle,
                          child: ScenePhotoCard(
                            image: _middle,
                            size: const Size(232, 300),
                            radius: 28,
                            progress: middle,
                            angle: 0.06,
                            restAngle: 0.015,
                            offset: Offset.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SceneArrival(
                        progress: words,
                        from: 16,
                        child: Text(
                          'Nothing kept yet',
                          style: AppTextStyles.cardTitle.copyWith(
                            fontSize: 24,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SceneArrival(
                        progress: words,
                        from: 20,
                        child: Text(
                          'Tap the heart on anything you like and it waits '
                          'here, so you do not have to find it again.',
                          style: AppTextStyles.body.copyWith(
                            // Muted slate on this near-white page measures 4.4
                            // to 1, under the 4.5 a body line needs. Ink at 78%
                            // is 7.4 and still reads secondary.
                            color: AppColors.ink.withValues(alpha: 0.78),
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SceneArrival(
                        progress: button,
                        from: 22,
                        child: PrimaryButton(
                          label: 'Find something to keep',
                          onPressed: widget.onBrowse,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              ),
            );

            if (centred) {
              return SizedBox(height: constraints.maxHeight, child: block);
            }
            return SingleChildScrollView(child: block);
          },
        ),
      ),
    );
  }
}

/// The kept heart, stamped on the front card: it arrives a beat after the card
/// it is stamped on, and lands with the system's spring rather than a fade.
class _Stamped extends StatelessWidget {
  const _Stamped({required this.progress, required this.child});

  final Animation<double> progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child,
        Positioned(
          right: -10,
          top: -10,
          child: AnimatedBuilder(
            animation: progress,
            builder: (BuildContext context, Widget? _) {
              final double t = Curves.easeOutBack.transform(
                progress.value.clamp(0.0, 1.0),
              );
              return Transform.scale(
                scale: 0.5 + 0.5 * t,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.20),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 26,
                    color: AppColors.surface,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
