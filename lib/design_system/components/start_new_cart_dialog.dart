import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/glass.dart';
import 'package:otlob_app/theme/app_colors.dart';

/// The dialog that asks before one cart replaces another.
///
/// It lives here, not inside the action that shows it, so the screen and the
/// goldens build the same dialog. A golden that constructs its own version
/// passes while the app is wrong, which is worse than no golden at all.
Widget startNewCartDialog({
  required String currentVendor,
  required String newBrand,
  required VoidCallback onStartNew,
  required VoidCallback onKeep,
}) {
  return GlassDialogCard(
    title: 'Start a new cart?',
    message: 'Your cart is from $currentVendor. Starting a new cart with '
        '$newBrand will clear it.',
    actions: <Widget>[
      // The quiet one: it is the destructive choice, so it does not carry the
      // brand colour, and it sits first so the safe way out is the last thing
      // the eye lands on.
      TextButton(
        onPressed: onStartNew,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.ink.withValues(alpha: 0.62),
        ),
        child: const Text('Start new cart'),
      ),
      TextButton(
        onPressed: onKeep,
        style: TextButton.styleFrom(foregroundColor: AppColors.primaryStrong),
        child: const Text('Keep my cart'),
      ),
    ],
  );
}
