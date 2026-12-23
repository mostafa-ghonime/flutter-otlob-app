import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Whether this build reports what the decoded photographs cost.
///
/// Off unless the build asks for it with `--dart-define=CACHE_PROBE=true`, so a
/// shipped build prints nothing and does no work.
const bool kCacheProbe = bool.fromEnvironment('CACHE_PROBE');

/// Prints the size of the image cache twice a second, in the running app.
///
/// A photograph is decoded at its own pixel size and kept decoded until the
/// cache evicts it, so the cache size is the app's real memory bill for its
/// pictures. Measuring it inside the app is the only way to see what a screen
/// actually holds: the file sizes on disk say nothing about the decoded bytes,
/// and a device's own profiler says nothing about which screen caused them.
///
/// The line is one shape so a recording can read it: `CACHESTATS mb=… bytes=…
/// count=… live=… pending=…`.
void startCacheProbe() {
  if (!kCacheProbe) {
    return;
  }
  Timer.periodic(const Duration(milliseconds: 500), (_) {
    final cache = PaintingBinding.instance.imageCache;
    final mb = cache.currentSizeBytes / (1024 * 1024);
    // ignore: avoid_print, printing the cache is what this probe is for
    print(
      'CACHESTATS mb=${mb.toStringAsFixed(2)} '
      'bytes=${cache.currentSizeBytes} '
      'count=${cache.currentSize} '
      'live=${cache.liveImageCount} '
      'pending=${cache.pendingImageCount}',
    );
  });
}
