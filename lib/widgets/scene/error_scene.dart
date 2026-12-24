import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/brand/app_photo.dart';
import 'package:otlob_app/design_system/glyphs/category_glyph.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/scene/scene_material.dart';

/// A page that failed to load.
///
/// The old one was a centred stack - mark, headline, line, button - on an empty
/// lower half, which is the arrangement the design was told three times not to
/// use. This is a composition instead: the photograph of what the reader was
/// looking for is still there at the top, dropped and held at an angle as if it
/// never quite landed, and the glass with the message on it comes over the top
/// of it from the right. The screen says what happened without emptying itself:
/// what they came for is still on it.
class ErrorScene extends StatefulWidget {
  const ErrorScene({
    required this.message,
    required this.onRetry,
    this.subject,
    this.title = 'That did not load',
    this.actionLabel = 'Try again',
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  /// The place that failed, when the caller knows it before the fetch: the
  /// dish, the kitchen, the page. It is the eyebrow, so a failed page still
  /// says whose page it is instead of leaving an apology on an anonymous
  /// screen.
  final String? subject;

  /// The headline. A page that does not exist is not a page that failed to
  /// load, so the caller can say which it is.
  final String title;

  /// What the one button does. "Try again" is right for a fetch that failed
  /// and wrong for an address that will never exist.
  final String actionLabel;

  @override
  State<ErrorScene> createState() => _ErrorSceneState();
}

class _ErrorSceneState extends State<ErrorScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.page + AppMotion.base,
  );

  static const String _photo =
      'assets/imagery/products/treated/vanilla-latte.jpg';

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    unawaited(precacheImage(AppPhoto.providerFor(context, _photo, 456), context));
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
    final photo = _slice(0, 0.6);
    final glass = _slice(0.24, 0.88);
    final button = _slice(0.55, 1);

    return ClipRect(
      // The photograph is the body of this page, so it covers the body. A fixed
      // 660 left a flat band under it on any screen taller than that: on a 844
      // phone the body is 788, so 128 points of nothing sat under the picture.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight.isFinite
              ? math.max(660, constraints.maxHeight)
              : 660;
          return DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFFF6EEE6), AppColors.surfaceAlt],
              ),
            ),
            child: SizedBox(
              height: constraints.minHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  // What they came for: still on the screen, held where it fell,
                  // and running the whole height of the page so there is no empty
                  // half under the message.
                  Positioned(
                    left: -34,
                    right: -34,
                    top: 4,
                    child: ScenePhotoCard(
                      asset: _photo,
                      // Taller than the box on purpose: the card is tilted, and a
                      // photograph that stops inside the page is the band again.
                      size: Size(456, math.max(640, height + 60)),
                      radius: 26,
                      progress: photo,
                      angle: -0.15,
                      restAngle: -0.07,
                    ),
                  ),
                  // The glass lies over its middle. The photograph reads through
                  // it - the blur separates the words from the picture, not a fill.
                  Positioned(
                    left: 22,
                    right: 22,
                    top: 286,
                    child: Transform.rotate(
                      angle: 0.018,
                      child: SceneArrival(
                        progress: glass,
                        from: 30,
                        child: SceneGlass(
                          // The photograph reads through the pane's right half; the
                          // words sit on its solid left end, which is where the
                          // contrast is measured. A flat fill hid the picture and a
                          // flat 0.62 let it through the words instead.
                          strong: 0.86,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: Color.lerp(
                                          AppColors.surface,
                                          AppColors.primary,
                                          0.22,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: const NavMark(
                                        kind: NavMarkKind.offline,
                                        filled: false,
                                        color: AppColors.ink,
                                        size: 46 * kMarkShare,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    if (widget.subject != null)
                                      Expanded(
                                        child: Text(
                                          widget.subject!.toUpperCase(),
                                          style: AppTextStyles.label.copyWith(
                                            color: AppColors.ink.withValues(
                                              alpha: 0.86,
                                            ),
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  widget.title,
                                  style: AppTextStyles.cardTitle.copyWith(
                                    fontSize: 24,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  widget.message,
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.ink.withValues(
                                      alpha: 0.74,
                                    ),
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                SceneArrival(
                                  progress: button,
                                  from: 20,
                                  child: PrimaryButton(
                                    label: widget.actionLabel,
                                    onPressed: widget.onRetry,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
