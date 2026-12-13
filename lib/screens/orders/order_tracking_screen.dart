import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/currency.dart';
import '../../widgets/status_chip.dart';

/// One order, followed from the kitchen to the door.
///
/// The steps are derived from the order's own status: a delivered order has
/// walked all four, a cancelled one stops at the first and says so, and a
/// processing order sits on the step its status names.
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({required this.order, super.key});

  final Order order;

  static const List<String> _steps = <String>[
    'Order placed',
    'In the kitchen',
    'On the way',
    'Delivered',
  ];

  static const List<String> _notes = <String>[
    'We sent your order to the restaurant.',
    'The kitchen is cooking your order now.',
    'Your rider picked the order up.',
    'Handed over at your address.',
  ];

  int get _currentStep {
    return switch (order.status) {
      OrderStatus.delivered => 3,
      OrderStatus.processing => 1,
      OrderStatus.cancelled => 0,
    };
  }

  String get _headline {
    return switch (order.status) {
      OrderStatus.delivered => 'Delivered to your door',
      OrderStatus.processing => 'On its way to you',
      OrderStatus.cancelled => 'Cancelled',
    };
  }

  String get _eta {
    final DateTime arrival = order.placedAt.add(const Duration(minutes: 28));
    final String time = '${arrival.hour.toString().padLeft(2, '0')}:'
        '${arrival.minute.toString().padLeft(2, '0')}';
    return switch (order.status) {
      OrderStatus.delivered => 'Handed over at $time',
      OrderStatus.processing => 'Arriving around $time',
      OrderStatus.cancelled => 'Refunded to your original payment',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: Text('Order ${order.number}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(_headline, style: AppTextStyles.section),
                    ),
                    StatusChip(status: order.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_eta, style: AppTextStyles.meta),
                const SizedBox(height: 16),
                for (int i = 0; i < _steps.length; i++)
                  _Step(
                    title: _steps[i],
                    note: _notes[i],
                    done: i <= _currentStep && order.status != OrderStatus.cancelled,
                    current: i == _currentStep && order.status == OrderStatus.processing,
                    last: i == _steps.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: <Widget>[
                _Row(label: 'Placed', value: _formatPlaced(order.placedAt)),
                const SizedBox(height: 10),
                _Row(label: 'Items', value: '${order.itemCount}'),
                const SizedBox(height: 10),
                _Row(label: 'Delivery', value: order.deliveryType),
                const SizedBox(height: 10),
                _Row(label: 'Total', value: formatEgp(order.total)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Need a hand?', style: AppTextStyles.cardTitle),
                const SizedBox(height: 6),
                Text(
                  'Call the kitchen on 16 123 and quote order ${order.number}.',
                  style: AppTextStyles.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatPlaced(DateTime placedAt) {
    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final String hour = placedAt.hour.toString().padLeft(2, '0');
    final String minute = placedAt.minute.toString().padLeft(2, '0');
    return '${placedAt.day} ${months[placedAt.month - 1]} · $hour:$minute';
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.title,
    required this.note,
    required this.done,
    required this.current,
    required this.last,
  });

  final String title;
  final String note;
  final bool done;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final Color dot = done ? AppColors.primary : AppColors.line;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Column(
          children: <Widget>[
            Container(
              width: 14,
              height: 14,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(
                color: done ? dot : AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: dot, width: 2),
              ),
            ),
            if (!last)
              Container(
                width: 2,
                height: 38,
                color: done ? AppColors.primarySoft : AppColors.line,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: done ? AppColors.ink : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  current ? note : (done ? note : 'Waiting'),
                  style: AppTextStyles.meta,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(label, style: AppTextStyles.meta),
        const Spacer(),
        Text(value, style: AppTextStyles.cardTitle.copyWith(fontSize: 14)),
      ],
    );
  }
}
