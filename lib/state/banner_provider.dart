import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Which slide the home banner is on, and the clock that moves it.
///
/// This lives outside the widget tree on purpose. The first version kept the
/// index and the timer inside the banner's State, and any remount of that
/// State started the five seconds again, so the banner never turned. A value
/// that outlives the widget cannot be lost by a remount, and the next
/// stateful thing placed in the same slot inherits the same safety.
class BannerController extends ChangeNotifier {
  BannerController({
    required this.count,
    this.interval = const Duration(seconds: 5),
  }) {
    _start();
  }

  final int count;
  final Duration interval;

  int _index = 0;
  Timer? _timer;
  bool _paused = false;
  bool _autoAdvance = true;

  int get index => _index;

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => next());
  }

  void next() => _goTo(_index + 1);

  void previous() => _goTo(_index - 1);

  void goTo(int index) => _goTo(index);

  /// A finger on the banner owns it: the clock stops, and the next slide gets
  /// its full interval from the moment the finger lets go.
  void hold() {
    _paused = true;
    _timer?.cancel();
    _timer = null;
  }

  void release() {
    _paused = false;
    _start();
  }

  /// Reduced motion means no self-moving content.
  ///
  /// Idempotent on purpose: a widget calls this from build, and a call that
  /// restarted the clock every build would mean the clock never reaches its
  /// interval. Only a change of state touches the timer.
  void setAutoAdvance(bool enabled) {
    if (enabled == _autoAdvance) {
      return;
    }
    _autoAdvance = enabled;
    if (enabled) {
      if (!_paused) {
        _start();
      }
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _goTo(int raw) {
    if (count <= 0) {
      return;
    }
    final next = (raw % count + count) % count;
    if (next == _index) {
      return;
    }
    _index = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final ChangeNotifierProvider<BannerController> bannerProvider =
    ChangeNotifierProvider<BannerController>(
      (ref) => BannerController(count: 3),
    );
