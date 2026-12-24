import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color foreground, Color background) = switch (status) {
      OrderStatus.delivered => (
        AppColors.statusDelivered,
        AppColors.statusDeliveredSoft,
      ),
      // A placed order is not yet in the kitchen, so it carries the neutral
      // pair rather than the kitchen's.
      OrderStatus.placed => (
        AppColors.muted,
        AppColors.surfaceSoft,
      ),
      OrderStatus.processing => (
        AppColors.statusProcessing,
        AppColors.statusProcessingSoft,
      ),
      OrderStatus.cancelled => (
        AppColors.statusCancelled,
        AppColors.statusCancelledSoft,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(OtlobRadius.card),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: AppTextStyles.meta.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
