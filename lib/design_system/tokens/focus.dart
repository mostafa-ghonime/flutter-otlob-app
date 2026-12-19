import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/colors.dart';

/// The focus rule, in one place, so every focusable widget answers the same
/// way when the keyboard reaches it.
///
/// A ring and a halo, drawn with a shadow rather than an outline: an outline
/// is not clipped by a rounded parent, and it cannot animate its width without
/// the layout moving. The halo is the same coral at 18%, so the ring reads on
/// a white card, on paper, and on a coral fill.
abstract final class OtlobFocus {
  static const double ringWidth = 2;
  static const double haloWidth = 4;
  static const double offset = 2;

  static const Color ring = OtlobColors.brandStrong;
  static const Color halo = Color(0x2EC93F22);

  /// Focus is not hover: hover lifts a surface by a step, focus draws the ring.
  /// A widget with a rounded shape passes the shadows to its decoration.
  static List<BoxShadow> shadows({required bool focused}) => focused
      ? const <BoxShadow>[
          BoxShadow(color: ring, spreadRadius: ringWidth),
          BoxShadow(color: halo, spreadRadius: haloWidth + ringWidth),
        ]
      : const <BoxShadow>[];
}
