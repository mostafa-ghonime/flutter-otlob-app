import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/launch_memory.dart';

/// The first screen: the monogram arriving, then the app opens.
///
/// The arrival is the mark's own motion, one controller: the M
/// drawing as one stroke, the route travelling with the dot on its tip, the
/// bowl sweeping and closing around the landed dot, the bar, and one coral
/// ring. It reads as an order arriving, which is the idea the mark is built
/// on. The hold is the safety net for a test or a slow frame: the app opens on
/// the animation finishing, or on the hold, whichever comes first.
/// Which arrival to play.
enum SplashMode {
  /// Full on the first launch of this install, short on every launch after.
  auto,

  /// The full arrival, exactly as the mark's motion spec lays it out, on the
  /// first-launch clock.
  full,

  /// The same beats on the returning clock.
  compact,
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({this.holdFor, this.mode = SplashMode.auto, super.key});

  /// How long the mark is on screen at most before the app opens. Left null,
  /// it follows the arrival: 4.2s full, 1.6s short.
  final Duration? holdFor;

  final SplashMode mode;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _hold;
  bool _opened = false;
  SplashMode? _mode;

  @override
  void initState() {
    super.initState();
    unawaited(_resolve());
  }

  Future<void> _resolve() async {
    final mode = switch (widget.mode) {
      SplashMode.auto =>
        await LaunchMemory.arrivalSeen() ? SplashMode.compact : SplashMode.full,
      final fixed => fixed,
    };
    if (!mounted) {
      return;
    }
    setState(() => _mode = mode);
    if (mode == SplashMode.full) {
      unawaited(LaunchMemory.markArrivalSeen());
    }
    // The hold follows the arrival it is holding for, plus the frame it takes
    // the app to open: a hold that outlives the animation leaves the finished
    // mark sitting there, which is the "is it broken?" pause this screen is
    // meant to avoid.
    _hold = Timer(
      widget.holdFor ??
          Duration(
            milliseconds:
                (mode == SplashMode.full
                        ? MarkArrivalLength.firstLaunch
                        : MarkArrivalLength.returning)
                    .milliseconds +
                200,
          ),
      _open,
    );
  }

  void _open() {
    if (!mounted || _opened) {
      return;
    }
    _opened = true;
    _hold?.cancel();
    final signedIn = AppServices.auth?.isSignedIn ?? false;
    context.go(signedIn ? AppRoutes.home : AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = _mode;
    final size = MediaQuery.sizeOf(context).width * 0.61;
    return Scaffold(
      backgroundColor: OtlobColors.paper,
      // A splash has nothing to press, so the keyboard has nothing to land on:
      // excluding focus keeps a Tab from stopping on a full-screen nothing.
      body: ExcludeFocus(
        // Nothing at all until the launch is known: a mark that jumps size
        // when the answer arrives is worse than a moment of paper.
        child: mode == null
            ? const SizedBox.expand()
            : Center(
                child: Transform.translate(
                  // The mark's ink sits in the upper half of its square box, so
                  // the box is nudged down to put the ink a touch above centre.
                  offset: Offset(
                    0,
                    size * 0.234 - MediaQuery.sizeOf(context).height * 0.03,
                  ),
                  child: MgMarkArrival(
                    size: size,
                    loop: false,
                    // A first launch gets the longer version; a launch after
                    // that gets the short one, because the person is waiting.
                    length: mode == SplashMode.compact
                        ? MarkArrivalLength.returning
                        : MarkArrivalLength.firstLaunch,
                    onComplete: _open,
                  ),
                ),
              ),
      ),
    );
  }
}
