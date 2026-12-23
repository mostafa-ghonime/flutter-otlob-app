import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// The splash's ground, decoded before the first frame.
///
/// The screen opens on a photograph, and a photograph that arrives after the
/// frame is a dark hold that reads as the app hanging. So the file is read and
/// decoded before `runApp`, and the splash paints the decoded image directly.
/// The native launch background is the same ink, so the handover from the
/// platform's launch screen to the first Flutter frame is invisible.
abstract final class SplashGround {
  static const String asset =
      'assets/imagery/products/treated/vanilla-latte.jpg';

  static ui.Image? image;

  /// Reads and decodes the ground. Failure is not fatal: the splash falls back
  /// to the asset image and the ramp still covers the frame.
  static Future<void> warm() async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
      );
      final frame = await codec.getNextFrame();
      image = frame.image;
    } on Object {
      image = null;
    }
  }
}
