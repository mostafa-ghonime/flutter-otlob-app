import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/theme/app_colors.dart';

/// Puts the web build inside a phone on a wide screen.
///
/// The app is a phone app. Opened in a laptop browser at full width it would
/// stretch a 390 wide layout across 1440 and read as a tablet that was never
/// designed. On a wide viewport this draws the app at phone width, centred, in
/// a rounded frame on a calm brand surface, the way a design case study shows a
/// running build.
///
/// The child is given the frame's own size through [MediaQuery], not the
/// browser's, so every breakpoint, safe area and layout decision inside the app
/// still answers to a phone. Narrow windows and every non-web build get the
/// child untouched: the frame is a web presentation detail and nothing else.
class WebPhoneFrame extends StatelessWidget {
  const WebPhoneFrame({required this.child, super.key});

  final Widget child;

  /// Below this viewport width the app draws as it always has.
  static const double minViewportWidth = 600;

  /// The frame, in logical pixels: the height and width of the phone the
  /// screenshots are taken at.
  static const double frameWidth = 430;
  static const double frameHeight = 932;

  static const double _corner = 44;
  static const double _pagePadding = 24;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return child;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= minViewportWidth) {
          return child;
        }
        // A short window shrinks the whole frame, corner radius included,
        // rather than cropping the bottom of the phone.
        final scale = math.min<double>(
          1,
          math.min<double>(
            (constraints.maxWidth - 2 * _pagePadding) / frameWidth,
            (constraints.maxHeight.isFinite
                    ? constraints.maxHeight - 2 * _pagePadding
                    : frameHeight) /
                frameHeight,
          ),
        );
        return ColoredBox(
          color: AppColors.primaryTint,
          child: Center(
            child: SizedBox(
              width: frameWidth * scale,
              height: frameHeight * scale,
              child: Transform.scale(
                scale: scale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(_corner),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x1A2B1D17),
                        blurRadius: 40,
                        offset: Offset(0, 18),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_corner),
                    child: SizedBox(
                      width: frameWidth,
                      height: frameHeight,
                      child: MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          size: const Size(frameWidth, frameHeight),
                          padding: EdgeInsets.zero,
                          viewPadding: EdgeInsets.zero,
                          viewInsets: EdgeInsets.zero,
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
