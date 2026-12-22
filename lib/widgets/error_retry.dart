import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/widgets/scene/error_scene.dart';

/// Shown when a page or a list fails to load.
///
/// Every screen in the app fails the same way, so this is one composition, not
/// one per screen: a photograph of what the reader was looking for, still on the
/// screen and held where it fell, with the message on glass over it. A failure
/// is not an empty list, so it no longer borrows the empty state's centred
/// stack; that arrangement is the one the design rejected.
class ErrorRetry extends StatelessWidget {
  const ErrorRetry({
    required this.message,
    required this.onRetry,
    this.subject,
    super.key,
  });

  /// The place that failed, when the caller knows it before the fetch: the
  /// dish, the kitchen, the page.
  final String? subject;

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ErrorScene(
      message: message,
      onRetry: onRetry,
      subject: subject,
    );
  }
}
