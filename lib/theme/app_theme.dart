import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/motion/page_transitions.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// One Material theme, built from the tokens in [AppColors] and [AppTextStyles].
abstract final class AppTheme {
  static const double radius = OtlobRadius.card;
  static const double screenPadding = OtlobSpace.screen;

  /// One shadow for every card surface, so depth is a token and not a
  /// different guess on every screen.
  static const List<BoxShadow> cardShadow = OtlobElevation.low;

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      // One transition for every push in the app, defined once.
      pageTransitionsTheme: kOtlobPageTransitions,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surfaceAlt,
      fontFamily: AppTextStyles.fontFamily,
      splashFactory: InkSparkle.splashFactory,
      // Material's own focus fill is switched off: it paints a pale disc over
      // the whole control, which washed out the coral of the primary button
      // and told a keyboard user less than the ring does. Every Material
      // control that takes focus now carries FocusHalo instead, so the ring
      // is the only focus mark and it looks the same everywhere.
      focusColor: const Color(0x00000000),
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.display,
        headlineSmall: AppTextStyles.screenTitle,
        titleMedium: AppTextStyles.section,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.meta,
        labelSmall: AppTextStyles.label,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surfaceAlt,
        surfaceTintColor: Color(0x00000000),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.section,
        iconTheme: IconThemeData(color: AppColors.ink, size: 22),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceSoft,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: AppTextStyles.bodyMuted,
        // A validation message that does not fit is wrapped, not cut: the
        // longest one in the app is a sentence, and half a sentence tells the
        // reader nothing about what to fix.
        errorMaxLines: 2,
        border: _border(AppColors.line),
        enabledBorder: _border(AppColors.line),
        focusedBorder: _border(AppColors.primary, width: 1.4),
        errorBorder: _border(AppColors.primary),
        focusedErrorBorder: _border(AppColors.primary, width: 1.4),
        errorStyle: const TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 11,
          height: 1.3,
          color: AppColors.primaryStrong,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(OtlobRadius.control)),
        side: const BorderSide(color: AppColors.line, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.primary
              : const Color(0x00000000);
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: AppTextStyles.body.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OtlobRadius.chip),
        ),
      ),
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(OtlobRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
