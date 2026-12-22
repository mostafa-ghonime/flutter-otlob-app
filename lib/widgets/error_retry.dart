import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/nav_marks.dart';

/// Shown when a page or a list fails to load.
///
/// A failure and an empty list are the same shape of moment to the person
/// looking at the screen: something they expected is not here, and there is
/// one thing to do about it. So this is not its own design. It is the empty
/// state's stage, eyebrow, headline and single action, with the mark swapped
/// for the one that means the answer never arrived. Two designs for one moment
/// would tell the reader they had landed in two different apps.
class ErrorRetry extends StatelessWidget {
  const ErrorRetry({
    required this.message,
    required this.onRetry,
    this.subject,
    super.key,
  });

  /// The place that failed, when the caller knows it before the fetch: the
  /// dish, the kitchen, the page. It is the state's eyebrow, the same line the
  /// empty states carry, so a failed page still says whose page it is instead
  /// of leaving a bare apology on an anonymous screen.
  final String? subject;

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      eyebrow: subject,
      mark: NavMarkKind.offline,
      tint: AppColors.primaryTint,
      title: 'Something went wrong',
      message: message,
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}
