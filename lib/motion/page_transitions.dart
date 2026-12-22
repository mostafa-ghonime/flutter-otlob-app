import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/motion/app_motion.dart';

/// The app's one page transition: the page that arrives fades up while it
/// settles the last few pixels into place, and the page it covers stays where
/// it is.
///
/// This lives in the theme rather than on the routes. Every push in the app
/// goes through [PageTransitionsTheme], so a screen cannot arrive with a
/// different animation because its route was written on a different day, and
/// the same answer is given on Android, on iOS and in the web build. Before
/// this, nine routes used the platform default (a zoom on desktop web, a
/// predictive-back slide on Android), seven slid along a shared axis and three
/// faded through: three languages for one gesture.
///
/// A recording build can slow it (`--dart-define=MOTION_SCALE=4`), the same
/// switch every other entrance answers to, so the arrival can be inspected
/// frame by frame.
///
/// Only the page moves. The page's own content is built at the first frame and
/// is there when the transition starts, so the arrival never delays what the
/// reader came to see.
class OtlobPageTransitionsBuilder extends PageTransitionsBuilder {
  const OtlobPageTransitionsBuilder();

  /// Arriving is slower than leaving, the same asymmetry the rest of the
  /// system uses: the screen being read settles, the one being left gets out
  /// of the way.
  @override
  Duration get transitionDuration => AppMotion.slow * kMotionCaptureScale;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) {
      return child;
    }
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.emphasised,
      reverseCurve: AppMotion.exit,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// The one place a push is given its animation: the app's theme.
///
/// Every platform is mapped to the same builder on purpose. A page that
/// arrives should look the same whether the app is running in a browser on a
/// laptop, on Android or on an iPhone; the platform's own transition is a
/// different product's answer, not this one's.
const PageTransitionsTheme kOtlobPageTransitions = PageTransitionsTheme(
  builders: <TargetPlatform, PageTransitionsBuilder>{
    TargetPlatform.android: OtlobPageTransitionsBuilder(),
    TargetPlatform.iOS: OtlobPageTransitionsBuilder(),
    TargetPlatform.macOS: OtlobPageTransitionsBuilder(),
    TargetPlatform.linux: OtlobPageTransitionsBuilder(),
    TargetPlatform.windows: OtlobPageTransitionsBuilder(),
    TargetPlatform.fuchsia: OtlobPageTransitionsBuilder(),
  },
);
