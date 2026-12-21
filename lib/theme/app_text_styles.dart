import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';

/// The type names the screens already use, pointed at [OtlobType].
abstract final class AppTextStyles {
  static const String fontFamily = OtlobType.family;

  static const TextStyle display = OtlobType.display;
  static const TextStyle screenTitle = OtlobType.screenTitle;
  static const TextStyle section = OtlobType.section;
  static const TextStyle cardTitle = OtlobType.cardTitle;
  static const TextStyle price = OtlobType.price;
  static const TextStyle body = OtlobType.body;
  static const TextStyle bodyMuted = OtlobType.bodyMuted;
  static const TextStyle meta = OtlobType.meta;
  static const TextStyle metaTabular = OtlobType.metaTabular;
  static const TextStyle label = OtlobType.label;
  static const TextStyle button = OtlobType.button;
}
