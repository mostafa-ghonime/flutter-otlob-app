import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/motion/app_motion.dart';

/// An icon that answers a pointer and a tap the way a button does.
///
/// The set used to be drawings: a stroke on paper that changed colour when the
/// state changed and nothing else, so a finger on it got no answer until the
/// screen it opened arrived. Three states live here now, and every icon in the
/// app gets them the same way:
///
/// * resting - the colour its surface gives it;
/// * hover - a step toward the brand, and a small lift, so a pointer over a
///   control says which control it is on;
/// * pressed - down to 0.9 of its size, which is the smallest gesture that
///   reads as "this one, now", then a spring back on release.
///
/// The pulse is a property of the icon and not of the thing it opens, so a bell
/// that rings, a heart that fills and a bag that lifts are one behaviour with
/// three drawings, not three behaviours.
class LiveIcon extends StatefulWidget {
  const LiveIcon({
    required this.builder,
    this.color,
    this.activeColor = OtlobColors.brandStrong,
    this.selectedColor,
    this.selected = false,
    this.selectedMark = false,
    this.enabled = true,
    this.pulse = true,
    this.hoverScale = 1.08,
    this.pressScale = 0.9,
    super.key,
  });

  /// Builds the drawing in the colour the current state asks for. A null means
  /// "no state is overriding this one", so the drawing keeps the colour its own
  /// set gives it and the icon is never recoloured just for passing through.
  final Widget Function(Color? color) builder;

  /// The resting colour. Null leaves the drawing's own colour alone.
  final Color? color;

  /// The colour a pointer and a finger ask for. The darker coral, because a
  /// thin stroke in the light coral on paper is 2.7:1 and the darker one is
  /// 6.4:1: hover is a state, and a state has to be legible.
  final Color activeColor;

  /// The colour of a selected icon. Null keeps the resting colour, which is
  /// what a surface that already paints its selection passes.
  final Color? selectedColor;

  final bool selected;

  /// Marks a selected icon with a coral dot under the drawing, so the state is
  /// not carried by colour alone: a reader who cannot separate two corals still
  /// sees which destination is current. The dot is the mark the set's own rule
  /// names (a full-opacity outline plus a coral dot), and it is only drawn when
  /// the surface has no other mark of its own: a chip that fills its ground and
  /// a tab that lifts its whole body already say it.
  final bool selectedMark;

  final bool enabled;

  /// A spring on release, for the icons where the tap is the event: the bell,
  /// the heart, the cart. A chevron that opens a page does not need one.
  final bool pulse;

  /// How far the drawing grows under a pointer, and shrinks under a finger.
  /// A surface that already presses its whole body passes 1 for the press, so
  /// the icon and its circle move once instead of twice.
  final double hoverScale;
  final double pressScale;

  @override
  State<LiveIcon> createState() => _LiveIconState();
}

class _LiveIconState extends State<LiveIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _bounce =
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 1,
            end: 1.16,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 35,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 1.16,
            end: 0.97,
          ).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 30,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 0.97,
            end: 1,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 35,
        ),
      ]).animate(_spring);

  bool _hovered = false;
  bool _pressed = false;

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }

  Color? get _colour {
    if (!widget.enabled) {
      return widget.color;
    }
    if (_hovered || _pressed) {
      return widget.activeColor;
    }
    if (widget.selected) {
      return widget.selectedColor ?? widget.color;
    }
    return widget.color;
  }

  double get _scale {
    if (!widget.enabled) {
      return 1;
    }
    if (_pressed) {
      return widget.pressScale;
    }
    if (_hovered) {
      return widget.hoverScale;
    }
    // Selection is the surface's business: a tab already lifts the whole item
    // and a chip already changes its ground, so the icon does not add a third
    // movement of its own.
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.of(context, AppMotion.fast);

    return MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => _set(hovered: true),
      onExit: (_) => _set(hovered: false, pressed: false),
      child: Listener(
        onPointerDown: (_) => _set(pressed: true),
        onPointerUp: (_) {
          _set(pressed: false);
          if (widget.pulse && widget.enabled && !AppMotion.reduced(context)) {
            _spring.forward(from: 0);
          }
        },
        onPointerCancel: (_) => _set(pressed: false),
        child: AnimatedBuilder(
          animation: _bounce,
          builder: (context, _) {
            final resting = _colour;
            final colour = resting == null
                ? widget.builder(null)
                : TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: resting),
                    duration: duration,
                    curve: Curves.easeOut,
                    builder: (context, value, _) {
                      return widget.builder(value ?? resting);
                    },
                  );
            // A transform at rest is a subpixel shift on every icon in the app:
            // the drawing is the same but it lands between pixels, which shows
            // up as a blurry glyph. So the transform only exists while the
            // icon is actually moving.
            final scale = _spring.isAnimating ? _scale * _bounce.value : _scale;
            Widget drawing = colour;
            if (scale != 1) {
              drawing = AnimatedScale(
                scale: scale,
                duration: _spring.isAnimating ? Duration.zero : duration,
                curve: AppMotion.press,
                child: colour,
              );
            }
            if (!widget.selectedMark || !widget.selected) {
              return drawing;
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                drawing,
                const SizedBox(height: 3),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: OtlobColors.brand,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _set({bool? hovered, bool? pressed}) {
    final nextHover = hovered ?? _hovered;
    final nextPress = pressed ?? _pressed;
    if (nextHover == _hovered && nextPress == _pressed) {
      return;
    }
    setState(() {
      _hovered = nextHover;
      _pressed = nextPress;
    });
  }
}
