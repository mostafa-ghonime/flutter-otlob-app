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
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'Order ${order.number}',
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                ),
                const Spacer(),
                StatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(formatDate(order.placedAt), style: AppTextStyles.meta.copyWith(fontSize: 12)),
            const SizedBox(height: 17),
            Row(
              children: <Widget>[
                for (final String photo in order.photos)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ProductThumb(
                      icon: Icons.restaurant_rounded,
                      tint: 0,
                      imageAsset: photo,
                      size: 50,
                      radius: 12,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Container(height: 1, color: AppColors.line),
            const SizedBox(height: 26),
            Row(
              children: <Widget>[
                Text(
                  '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'} \u00b7 ${order.deliveryType}',
                  style: AppTextStyles.meta.copyWith(fontSize: 12),
                ),
                const Spacer(),
                Text(formatEgp(order.total), style: AppTextStyles.price.copyWith(fontSize: 15)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
