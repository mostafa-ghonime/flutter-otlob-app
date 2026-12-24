import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/glass.dart';
import 'package:otlob_app/motion/app_motion.dart';

/// Opens a bottom sheet at the app's own pace.
///
/// The default sheet runs on the framework's timing, which is neither this
/// app's duration nor its curve: it arrives faster than a page and settles on a
/// different ease. A sheet is the frame's floor rising, so it moves like the
/// rest of the frame - [AppMotion.slow] on the way up, the exit curve on the
/// way down, and nothing at all under reduced motion.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) async {
  final controller = AnimationController(
    vsync: Navigator.of(context),
    duration: AppMotion.of(context, AppMotion.slow),
    reverseDuration: AppMotion.of(context, AppMotion.fast),
  );
  try {
    return await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      barrierColor: appBarrier,
      transitionAnimationController: controller,
      builder: builder,
    );
  } finally {
    // The sheet's future resolves the moment the route is popped, which is when
    // the exit starts - not when it ends. Disposing here would cut the exit
    // short and leave the sheet painted at full height over the page for good,
    // so let the exit finish on its own controller before letting it go.
    if (controller.isAnimating) {
      await controller.reverse();
    }
    controller.dispose();
  }
}
