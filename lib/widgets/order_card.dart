import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency.dart';
import 'product_thumb.dart';
import 'status_chip.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({required this.order, this.onTap, super.key});

  final Order order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'Order ${order.number}',
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 14),
                ),
                const Spacer(),
                StatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Text(formatDate(order.placedAt), style: AppTextStyles.meta.copyWith(fontSize: 11.5)),
                const SizedBox(width: 12),
                for (final String photo in order.photos)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ProductThumb(
                      icon: Icons.restaurant_rounded,
                      tint: 0,
                      imageAsset: photo,
                      size: 34,
                      radius: 9,
                    ),
                  ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '${order.itemCount} items · ${order.deliveryType}',
                      style: AppTextStyles.meta.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 3),
                    Text(formatEgp(order.total), style: AppTextStyles.price.copyWith(fontSize: 14)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
