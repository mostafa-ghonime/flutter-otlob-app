import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/mg_mark.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';
import 'package:otlob_app/design_system/tokens/motion.dart';

/// Pull to refresh, with the app's own mark doing the waiting.
///
/// The platform indicator is a grey ring with the app's accent colour on it,
/// which is the one place the identity stops. Here the mark itself comes down
/// with the pull: it fades and grows as the pull passes the threshold, turns
/// once while the refresh runs, and goes back up when the work is done.
///
/// It reads the scroll notifications of the child, so the child stays a plain
/// ListView and knows nothing about this.
class MgRefresh extends StatefulWidget {
  const MgRefresh({
    required this.onRefresh,
    required this.child,
    this.onPull,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// Reports the pull as it moves, so a screen can hide whatever the badge
  /// would otherwise double: the home header carries the same mark, and two
  /// marks stacked read as a drawing mistake, not as a refresh.
  final ValueChanged<double>? onPull;

  /// How far the pull has to travel before the refresh is armed.
  static const double threshold = 64;

  /// The furthest the content is pushed down, so a long pull does not drag the
  /// page off the screen.
  static const double maxPull = 108;

  @override
  State<MgRefresh> createState() => _MgRefreshState();
}

class _MgRefreshState extends State<MgRefresh>
    with SingleTickerProviderStateMixin {
  double _pull = 0;
  bool _refreshing = false;
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: OtlobMotion.skeleton * 2,
  );

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _setPull(double value) {
    final next = value.clamp(0, MgRefresh.maxPull).toDouble();
    if (next == _pull) {
      return;
    }
    widget.onPull?.call(next);
    setState(() => _pull = next);
  }

  bool _atTop(ScrollNotification notification) =>
      notification.metrics.extentBefore <= 0;

  bool _onScroll(ScrollNotification notification) {
    if (_refreshing) {
      return false;
    }
    if (notification is OverscrollNotification &&
        _atTop(notification) &&
        notification.dragDetails != null) {
      final delta = notification.overscroll;
      if (delta < 0) {
        _setPull(_pull - delta);
      }
    } else if (notification is ScrollUpdateNotification &&
        _atTop(notification) &&
        notification.dragDetails != null &&
        notification.scrollDelta != null &&
        notification.scrollDelta! < 0) {
      _setPull(_pull - notification.scrollDelta!);
    } else if (notification is ScrollEndNotification && _pull > 0) {
      if (_pull >= MgRefresh.threshold) {
        unawaited(_run());
      } else {
        _setPull(0);
      }
    }
    return false;
  }

  Future<void> _run() async {
    widget.onPull?.call(MgRefresh.threshold);
    setState(() {
      _refreshing = true;
      _pull = MgRefresh.threshold;
    });
    unawaited(_turn.repeat());
    try {
      await widget.onRefresh();
    } finally {
      _turn.stop();
      _turn.reset();
      if (mounted) {
        widget.onPull?.call(0);
        setState(() {
          _refreshing = false;
          _pull = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (OtlobMotion.reduced(context)) {
      return widget.child;
    }
    final armed = _pull >= MgRefresh.threshold;
    final shown = (_pull / MgRefresh.threshold).clamp(0.0, 1.0);
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Stack(
        children: <Widget>[
          Transform.translate(
            offset: Offset(0, _pull * 0.45),
            child: widget.child,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Opacity(
                opacity: shown,
                child: SizedBox(
                  height: _pull * 0.45 + 4,
                  child: Center(
                    child: RotationTransition(
                      turns: _refreshing
                          ? _turn
                          : AlwaysStoppedAnimation<double>(0),
                      child: Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: OtlobColors.surface,
                          border: Border.all(
                            color: armed ? OtlobColors.brand : OtlobColors.line,
                          ),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x140A192F),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Transform.scale(
                          scale: 0.7 + 0.3 * shown,
                          child: MgMark(size: 22, tone: MgTone.onPaper),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
