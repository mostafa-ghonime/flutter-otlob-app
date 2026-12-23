/// The design system layer: every value a screen is allowed to use.
///
/// Screens import this and nothing else from the design system. A screen that
/// needs a colour, a radius, a duration or a text style asks here, so one
/// change moves the whole app and no screen carries a private guess.
///
/// Today these tokens hold the values sampled from the Figma captures, which
/// is deliberate: the architecture moves first and the app looks the same.
/// The style gate replaces the values, not the call sites.
library;

export 'brand/absent_photo.dart';
export 'brand/category_tint.dart';
export 'brand/logo.dart';
export 'brand/mg_mark.dart';
export 'brand/no_photo_surface.dart';
export 'brand/stage_photo.dart';
export 'components/label_type.dart';
export 'components/otlob_field.dart';
export 'icons/icon_3d.dart';
export 'icons/otlob_icon.dart';
export 'motion/motion_widgets.dart';
export 'motion/shimmer_block.dart';
export 'tokens/colors.dart';
export 'tokens/elevation.dart';
export 'tokens/focus.dart';
export 'tokens/motion.dart';
export 'tokens/radius.dart';
export 'tokens/space.dart';
export 'tokens/type_scale.dart';
