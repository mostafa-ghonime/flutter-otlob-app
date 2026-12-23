/// The material the app's empty and failed screens are built from.
///
/// These three pieces came out of the cart's empty screen, which is the one the
/// design language was settled on: a photograph of a real dish set down at an
/// angle, a pane of glass laid over it, and words that arrive a beat later.
/// Each screen composes them its own way - the cart lays two photographs down
/// side by side, orders hangs one from a ticket, favourites fans three - so what
/// is shared is the material, not the layout.
library;

import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/app_photo.dart';

import 'package:otlob_app/theme/app_colors.dart';

/// A pane of glass: a blurred, milky sheet with a bright rim, so what sits
/// behind it comes through as colour and the words on it stay readable.
class SceneGlass extends StatelessWidget {
  const SceneGlass({
    required this.child,
    this.radius = 30,
    this.strong = 0.94,
    this.fadeToRight = true,
    super.key,
  });

  final Widget child;
  final double radius;

  /// How solid the left end is. Words sit there, so that end is measured
  /// against the worst pixel behind it; the right end is left near-clear so the
  /// photograph still shows through.
  final double strong;

  /// Whether the pane thins towards its right edge. A pane that carries words
  /// across its whole width keeps a flat scrim instead.
  final bool fadeToRight;

  @override
  Widget build(BuildContext context) {
    final scrim =
        Color.lerp(AppColors.surface, AppColors.primaryTint, 0.55)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                scrim.withValues(alpha: strong),
                scrim.withValues(alpha: fadeToRight ? (strong * 0.91) : strong),
                scrim.withValues(alpha: fadeToRight ? 0.30 : strong),
              ],
              stops: const <double>[0, 0.52, 1],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.72)),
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

/// A dish photograph set down at an angle.
///
/// It arrives tilted further over and a little low, then settles flat, which is
/// what makes it read as a card being put down rather than a picture appearing.
/// The card has its own colour under the photograph and its own ink floor over
/// it, so it is food-coloured from the first frame and the type on it stays
/// readable.
class ScenePhotoCard extends StatelessWidget {
  const ScenePhotoCard({
    required this.asset,
    required this.size,
    required this.radius,
    required this.progress,
    this.angle = 0,
    this.restAngle = 0,
    this.offset = Offset.zero,
    this.shadow = true,
    super.key,
  });

  final String asset;
  final Size size;
  final double radius;
  final Animation<double> progress;
  final double angle;
  final double restAngle;
  final Offset offset;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final t = progress.value;
        return Transform.translate(
          offset: offset + Offset(0, (1 - t) * 34),
          child: Transform.rotate(
            angle: restAngle + (angle - restAngle) * (1 - t),
            child: Opacity(
              // Never from nothing: at zero the card is already half there, so
              // the first frame is food rather than a grey rounded rectangle.
              opacity: 0.55 + 0.45 * t.clamp(0.0, 1.0),
              child: Container(
                width: size.width,
                height: size.height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: shadow
                      ? <BoxShadow>[
                          BoxShadow(
                            color: AppColors.ink.withValues(alpha: 0.18),
                            blurRadius: 26,
                            offset: const Offset(0, 14),
                          ),
                        ]
                      : null,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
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
                    // The same path every other photograph takes: decoded at
                    // the size this card is drawn, not at the file's 1200.
                    AppPhoto(
                      asset: asset,
                      width: size.width,
                      height: size.height,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            AppColors.ink.withValues(alpha: 0),
                            AppColors.ink.withValues(alpha: 0.10),
                            AppColors.ink.withValues(alpha: 0.55),
                          ],
                          stops: const <double>[0, 0.62, 1],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Fades and lifts its child into place as [progress] runs, on the app's
/// arriving curve.
class SceneArrival extends StatelessWidget {
  const SceneArrival({
    required this.progress,
    required this.child,
    this.from = 18,
    super.key,
  });

  final Animation<double> progress;
  final Widget child;
  final double from;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, inner) {
        final t = progress.value;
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
