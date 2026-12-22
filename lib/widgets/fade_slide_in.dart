import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/motion/page_arrival.dart';

/// Fades and lifts its child into place once, `delay` after it is first built.
///
/// Used for the staggered entrance of a screen's sections and cards: the eye
/// follows the order the design reads in, instead of everything appearing at
/// once. Returns the child untouched when motion is reduced.
/// Slows every entrance for motion recordings only. 1 in every shipped build.
const int _captureScale = int.fromEnvironment('MOTION_SCALE', defaultValue: 1);
const double kMotionCaptureScale = _captureScale < 1 ? 1 : _captureScale * 1.0;

class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    required this.child,
    this.delay = Duration.zero,
    this.offset = 14,
    this.duration,
    super.key,
  });

  final Widget child;

  /// How long after the first build this child starts arriving.
  final Duration delay;

  /// How far below its resting place the child starts, in logical pixels.
  final double offset;

  final Duration? duration;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: (widget.duration ?? AppMotion.base) * kMotionCaptureScale,
  );
  Timer? _timer;
  Timer? _wait;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A page is not always visible when its sections are built. A tab is built
    // once and kept alive, so its entrance would run at app start; a pushed
    // page is built while its transition is still playing, so its entrance
    // would run underneath the transition. Either way the reader meets a
    // finished screen. The entrance waits until the page is the one on screen.
    if (!PageArrivalScope.of(context)) {
      _started = false;
      _wait?.cancel();
      _timer?.cancel();
      if (_controller.value != 0) _controller.value = 0;
      return;
    }
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _startWhenVisible());
  }

  /// Starts the entrance once the page it belongs to is actually on screen.
  ///
  /// A page with no route of its own, such as a tab that is already mounted,
  /// starts at once. A route whose transition never completes would otherwise
  /// hold the entrance forever, so there is a floor on the wait as well.
  void _startWhenVisible() {
    if (!mounted) return;
    final Animation<double>? arrival = ModalRoute.of(context)?.animation;
    if (arrival == null || arrival.status == AnimationStatus.completed) {
      _begin();
      return;
    }
    void onStatus(AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        arrival.removeStatusListener(onStatus);
        _wait?.cancel();
        _begin();
      }
    }

    arrival.addStatusListener(onStatus);
    _wait = Timer(const Duration(milliseconds: 900), () {
      arrival.removeStatusListener(onStatus);
      if (mounted) _begin();
    });
  }

  void _begin() {
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(widget.delay * kMotionCaptureScale, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _wait?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return widget.child;
    }
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.enter,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, widget.offset / 100),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}
