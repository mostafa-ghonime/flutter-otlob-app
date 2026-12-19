import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// Shown when a list fails to load.
class ErrorRetry extends StatelessWidget {
  const ErrorRetry({
    required this.message,
    required this.onRetry,
    this.subject,
    super.key,
  });

  /// What the page was about, when the caller knows it before the fetch. A
  /// product page or a restaurant page still says whose page failed, instead
  /// of leaving a bare apology on an otherwise anonymous screen.
  final String? subject;

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (subject != null) ...<Widget>[
              Text(
                subject!,
                style: AppTextStyles.section.copyWith(color: AppColors.ink),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
            Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 36,
                color: AppColors.primaryStrong,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Something went wrong',
              style: AppTextStyles.section,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 160,
              child: PrimaryButton(label: 'Try again', onPressed: onRetry),
            ),
          ],
        ),
      ),
    );
  }
}
