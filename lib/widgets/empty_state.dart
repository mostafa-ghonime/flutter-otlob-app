import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/brand/live_logo.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

/// The page a list shows when it has nothing in it.
///
/// The mark is the picture here. An empty state used to stack the monogram on
/// top of a tinted icon circle, which read as two logos competing for the same
/// job, so the circle is gone and the monogram carries the moment on its own.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    // Scrollable, because the mark, the title and the message at 200% text are
    // taller than the space a screen leaves for an empty state.
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // An empty state is a screen with nothing on it, so the mark is
              // the one thing a pointer can reach: it draws itself for whoever
              // lands there.
              const LiveLogo(size: LogoSize.card),
              const SizedBox(height: 26),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.section,
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMuted,
              ),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: 18),
                FocusHalo(
                  radius: 10,
                  child: TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      textStyle: AppTextStyles.cardTitle,
                    ),
                    child: Text(actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
