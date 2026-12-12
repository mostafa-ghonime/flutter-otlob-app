import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../models/order.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/order_card.dart';
import '../../widgets/page_title.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Order> orders = <Order>[
      ...CartScope.of(context).placedOrders,
      ...Catalog.orders,
    ];

    if (orders.isEmpty) {
      return const SafeArea(
        bottom: false,
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No orders yet',
          message: 'Your first order will show up here with its live status.',
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        children: <Widget>[
          PageTitle(
            title: 'My Orders',
            subtitle: '${orders.length} ${orders.length == 1 ? 'order' : 'orders'}',
          ),
          const SizedBox(height: 18),
          for (final Order order in orders)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrderCard(
                order: order,
                onTap: () => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('Order tracking is not part of this build.')),
                  ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            'Orders from the last 30 days. Need help with an older one?',
            textAlign: TextAlign.center,
            style: AppTextStyles.meta.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
