import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';

/// Subtotal, delivery fee and total block.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({
    required this.subtotal,
    this.deliveryFee,
    this.total,
    this.title = 'Order summary',
    super.key,
  });

  final num subtotal;

  /// The shop's delivery cost, once the shop has said what it is. Null means
  /// the shop has not answered yet, and then the card prints the subtotal and
  /// says the delivery cost comes at checkout: a fee the app made up is a
  /// number the shop never sent, and the total under it would be built on it.
  final num? deliveryFee;

  /// The total, when there is one to print. Without a delivery fee there is no
  /// total either.
  final num? total;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.field),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: AppTextStyles.cardTitle),
          const SizedBox(height: 12),
          _Row(label: 'Subtotal', value: formatEgp(subtotal)),
          const SizedBox(height: 8),
          _Row(
            label: 'Delivery fee',
            value: switch (deliveryFee) {
              null => 'At checkout',
              0 => 'Free',
              final fee => formatEgp(fee),
            },
          ),
          if (total != null) ...<Widget>[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            _Row(label: 'Total', value: formatEgp(total!), emphasised: true),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.emphasised = false,
  });

  final String label;
  final String value;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final style = emphasised
        ? AppTextStyles.cardTitle.copyWith(fontSize: 15)
        : AppTextStyles.body.copyWith(color: AppColors.mutedBlue);
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: style)),
        // The value gives way rather than pushing the row past the card: "At
        // checkout" at a large text scale is wider than a price ever was.
        Flexible(
          child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.end,
          style: emphasised
              ? AppTextStyles.price.copyWith(
                  color: AppColors.primaryStrong,
                  fontSize: 17,
                )
              : AppTextStyles.body.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}
