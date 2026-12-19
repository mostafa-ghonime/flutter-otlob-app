import 'package:material_ui/material_ui.dart';

/// Depth in three steps and a scrim.
///
/// Nothing floats on a shadow alone: a surface is a sheet on paper, and the
/// hairline ring is what separates it at rest.
abstract final class OtlobElevation {
  /// At rest: a ring, no shadow.
  static const List<BoxShadow> none = <BoxShadow>[];

  /// A card that can be lifted by a finger.
  static const List<BoxShadow> low = <BoxShadow>[
    BoxShadow(color: Color(0x0F0A192F), blurRadius: 8, offset: Offset(0, 2)),
  ];

  /// A card that is being pressed, or a bar above content.
  static const List<BoxShadow> mid = <BoxShadow>[
    BoxShadow(color: Color(0x1A0A192F), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// A sheet over the page, with the scrim it needs to be legible on.
  static const List<BoxShadow> sheet = <BoxShadow>[
    BoxShadow(color: Color(0x1F0A192F), blurRadius: 40, offset: Offset(0, 20)),
  ];

  static const Color scrim = Color(0x730A192F);
}
