import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency.dart';

/// Subtotal, delivery fee and total block.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    this.title = 'Order summary',
    super.key,
  });

  final num subtotal;
  final num deliveryFee;
  final num total;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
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
            value: deliveryFee == 0 ? 'Free' : formatEgp(deliveryFee),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          _Row(label: 'Total', value: formatEgp(total), emphasised: true),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.emphasised = false});

  final String label;
  final String value;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = emphasised
        ? AppTextStyles.cardTitle.copyWith(fontSize: 15)
        : AppTextStyles.body.copyWith(color: AppColors.mutedBlue);
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: emphasised
              ? AppTextStyles.price.copyWith(color: AppColors.primary, fontSize: 17)
              : AppTextStyles.body.copyWith(color: AppColors.ink),
        ),
      ],
    );
  }
}
