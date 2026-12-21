import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/design_system/tokens/focus.dart';
import 'package:otlob_app/motion/app_motion.dart';

/// Puts the app's focus ring on any tappable surface, and lets the keyboard
/// press it.
///
/// Every surface in the app answers the keyboard the same way: the coral ring
/// from [OtlobFocus], drawn around the surface's own shape, and Enter or Space
/// doing what a finger does. The ring is a shadow, so it never moves the
/// layout, and it only appears when the platform says a focus highlight is
/// wanted, which is what keeps a mouse click from leaving a ring behind.
class FocusRing extends StatefulWidget {
  const FocusRing({
    required this.child,
    this.onTap,
    this.radius = 14,
    this.shape,
    this.enabled = true,
    this.gap = 0,
    super.key,
  });

  final Widget child;

  /// What the keyboard does when it presses the surface. Null makes the ring
  /// visual only, for a surface that handles its own tap.
  final VoidCallback? onTap;

  /// The corner the ring follows. Ignored when [shape] is set.
  final double radius;

  /// For a circular surface, so the ring is a circle too.
  final BoxShape? shape;

  final bool enabled;

  /// A ring drawn on a coral surface needs air between it and the fill, or the
  /// two corals touch and the ring stops reading. This is the width of that
  /// gap, in paper, drawn inside the ring.
  final double gap;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _focused = false;

  void _setFocused(bool value) {
    if (value != _focused && mounted) {
      setState(() => _focused = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ring = Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: <Widget>[
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: _Ring(
              focused: _focused,
              shape: widget.shape,
              radius: widget.radius,
              gap: widget.gap,
            ),
          ),
        ),
      ],
    );

    final focusable = FocusableActionDetector(
      enabled: widget.enabled,
      mouseCursor: widget.enabled
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onShowFocusHighlight: _setFocused,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: ring,
    );

    if (widget.onTap == null) {
      return focusable;
    }
    return GestureDetector(
      onTap: widget.enabled ? widget.onTap : null,
      child: focusable,
    );
  }
}

/// The same ring around a surface that already owns its focus.
///
/// A Material button or a [ListTile] brings its own focus node, so wrapping it
/// in [FocusRing] would add a second Tab stop on the same control. This
/// listens to the focus its child already has, skips traversal itself, and
/// draws the identical ring, so a keyboard reaches each control once.
class FocusHalo extends StatefulWidget {
  const FocusHalo({
    required this.child,
    this.radius = 14,
    this.shape,
    this.gap = 0,
    super.key,
  });

  final Widget child;

  /// The corner the ring follows. Ignored when [shape] is set.
  final double radius;

  /// For a circular control, so the ring is a circle too.
  final BoxShape? shape;

  /// See [FocusRing.gap].
  final double gap;

  @override
  State<FocusHalo> createState() => _FocusHaloState();
}

class _FocusHaloState extends State<FocusHalo> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      skipTraversal: true,
      canRequestFocus: false,
      onFocusChange: (value) {
        if (value != _focused && mounted) {
          setState(() => _focused = value);
        }
      },
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: <Widget>[
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: _Ring(
                focused: _focused,
                shape: widget.shape,
                radius: widget.radius,
                gap: widget.gap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The ring itself, painted over the surface's edge.
///
/// A border rather than a spread shadow: a shadow sits behind the child, so a
/// control with a see-through middle would come out as a filled coral disc.
/// A transparent border is always present, so turning the ring on never
/// changes the layout by a pixel.
class _Ring extends StatelessWidget {
  const _Ring({
    required this.focused,
    this.shape,
    this.radius = 14,
    this.gap = 0,
  });

  final bool focused;
  final BoxShape? shape;
  final double radius;
  final double gap;

  BoxDecoration _decoration(Color colour) => BoxDecoration(
    shape: shape ?? BoxShape.rectangle,
    borderRadius: shape == null ? BorderRadius.circular(radius) : null,
    border: Border.all(
      color: focused ? colour : const Color(0x00000000),
      width: OtlobFocus.ringWidth,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ring = AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      curve: AppMotion.press,
      decoration: _decoration(OtlobFocus.ring).copyWith(
        boxShadow: focused
            ? const <BoxShadow>[
                BoxShadow(
                  color: OtlobFocus.halo,
                  spreadRadius: OtlobFocus.haloWidth,
                ),
              ]
            : const <BoxShadow>[],
      ),
    );
    if (gap <= 0) {
      return ring;
    }
    // The paper gap sits inside the ring, so a coral surface keeps a visible
    // edge: the fill, then paper, then the ring.
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.fast),
            curve: AppMotion.press,
            decoration: _decoration(OtlobColors.paper).copyWith(
              border: Border.all(
                color: focused ? OtlobColors.paper : const Color(0x00000000),
                width: gap,
              ),
            ),
          ),
        ),
        Positioned(
          left: -gap,
          top: -gap,
          right: -gap,
          bottom: -gap,
          child: ring,
        ),
      ],
    );
  }
}
