import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/logo.dart';
import 'package:otlob_app/design_system/brand/mg_mark.dart';
import 'package:otlob_app/motion/app_motion.dart';

/// The mark, answering the pointer the way the rest of the app does.
///
/// The mark already knows how to arrive: the splash draws it, the home keeps it
/// looping. What it did not do is answer a reader. A mark that only ever plays
/// on its own clock is decoration; a mark that draws itself when a pointer
/// reaches it is the app's signature being written for the person looking at
/// it.
///
/// The rules, and the reason for each:
///
/// * at rest it is the still mark, complete, so a screenshot, a golden and a
///   reader who never moves a pointer all see the finished drawing;
/// * a pointer over it plays one arrival at [MarkArrivalLength.inline], the two
///   beats that survive a mark in a row beside text: the drawing appears and
///   the dot lands last;
/// * a finger on it dips it to 0.94, the same dip the destination bar uses, so
///   the press reads as the same app rather than as a different one;
/// * a keyboard reaching it plays the same arrival, because a focus state that
///   only paints a ring leaves a keyboard user without the thing the pointer
///   got;
/// * the system's reduce-motion setting stops all of it dead and leaves the
///   still mark, which is what that setting is for.
class LiveLogo extends StatefulWidget {
  const LiveLogo({
    required this.size,
    this.surface = LogoSurface.paper,
    this.clearSpace = false,
    this.loop = false,
    this.tempo,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final LogoSize size;
  final LogoSurface surface;
  final bool clearSpace;

  /// Keeps drawing, holding and returning for as long as the mark is on screen,
  /// which is the home's behaviour and not a header's.
  final bool loop;

  /// The tempo of one arrival, when [loop] is off. Null takes the two beats,
  /// which is the length a mark answers a pointer with. The full drawing is
  /// the splash's: it ends by erasing itself, which is a fine thing for a mark
  /// that is arriving on a screen of its own and the wrong thing under a
  /// pointer that is still there.
  final MarkArrivalLength? tempo;

  /// A tap does what the screen needs; the arrival plays either way.
  final VoidCallback? onTap;

  final String? semanticLabel;

  @override
  State<LiveLogo> createState() => _LiveLogoState();
}

class _LiveLogoState extends State<LiveLogo> {
  /// Which take of the arrival is on screen. Zero means the still mark: the
  /// first frame of every screen is the finished drawing, not an animation
  /// caught at its start.
  /// The full drawing where the strokes can read, stopped where the drawing
  /// ends; the two beats where they cannot.
  MarkArrivalLength get _tempo => widget.size.points >= LogoSize.card.points
      ? MarkArrivalLength.screen
      : MarkArrivalLength.inline;

  double? get _stopAt => _tempo == MarkArrivalLength.screen ? 0.6 : null;

  int _take = 0;
  bool _pressed = false;
  bool _hovered = false;

  void _play() {
    if (AppMotion.reduced(context)) {
      return;
    }
    setState(() => _take++);
  }

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.of(context, AppMotion.fast);

    final Widget mark = _take == 0
        ? OtlobLogo(
            size: widget.size,
            surface: widget.surface,
            clearSpace: widget.clearSpace,
          )
        : OtlobLogoArrival(
            key: ValueKey<int>(_take),
            size: widget.size,
            surface: widget.surface,
            clearSpace: widget.clearSpace,
            loop: widget.loop,
            stopAt: widget.loop ? null : _stopAt,
            length: widget.loop
                ? MarkArrivalLength.looping
                : widget.tempo ?? _tempo,
          );

    return Semantics(
      label: widget.semanticLabel,
      image: true,
      button: widget.onTap != null,
      child: FocusableActionDetector(
        mouseCursor: widget.onTap == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        onShowFocusHighlight: (bool focused) {
          if (focused) {
            _play();
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _play();
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: MouseRegion(
          onEnter: (_) {
            setState(() => _hovered = true);
            _play();
          },
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // The press belongs to a mark that does something. A decorative
            // mark, such as the one beside a screen's title, keeps the hover
            // lift and the arrival, and claims no tap: a press target that
            // answers with nothing is the defect this distinction removes.
            onTapDown: widget.onTap == null
                ? null
                : (_) => setState(() => _pressed = true),
            onTapUp: widget.onTap == null
                ? null
                : (_) => setState(() => _pressed = false),
            onTapCancel: widget.onTap == null
                ? null
                : () => setState(() => _pressed = false),
            onTap: widget.onTap == null
                ? null
                : () {
                    _play();
                    widget.onTap!.call();
                  },
            child: AnimatedScale(
              // The arrival says what the mark is; the lift says that the pointer
              // is on it, the same 1.06 the icon set uses, so the whole app
              // answers a pointer with one distance rather than several.
              scale: _pressed ? 0.94 : (_hovered ? 1.06 : 1),
              duration: duration,
              curve: AppMotion.press,
              child: mark,
            ),
          ),
        ),
      ),
    );
  }
}
