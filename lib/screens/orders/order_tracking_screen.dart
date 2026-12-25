import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/staggered_list_view.dart';
import 'package:otlob_app/widgets/status_chip.dart';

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
      OrderStatus.placed => 0,
      OrderStatus.cancelled => 0,
    };
  }

  /// The headline is the status, not a second opinion about it: the chip, the
  /// timeline and this line all say the same word.
  String get _headline {
    return switch (order.status) {
      OrderStatus.delivered => 'Delivered to your door',
      OrderStatus.placed => 'Order placed',
      OrderStatus.processing => order.status.label,
      OrderStatus.cancelled => 'Cancelled',
    };
  }

  String get _eta {
    final arrival = order.placedAt.add(const Duration(minutes: 28));
    final time =
        '${arrival.hour.toString().padLeft(2, '0')}:'
        '${arrival.minute.toString().padLeft(2, '0')}';
    return switch (order.status) {
      OrderStatus.delivered => 'Handed over at $time',
      // A placed order has no arrival time yet: the kitchen has not accepted
      // it, so an "arriving around" here would be a promise the app invented.
      OrderStatus.placed => 'Waiting for the kitchen to accept it',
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
        leading: FocusHalo(
          shape: BoxShape.circle,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            onPressed: () => context.popIfPossible(),
          ),
        ),
      ),
      // The status card is the page, so it is painted on the first frame: a
      // deep link or a restore must not open on an empty sheet while the rest
      // of the page fades in. The two blocks under it arrive on the app's 55ms
      // step with the 12px lift, the same rhythm as every other screen.
      body: StaggeredListView(
        solidCount: 1,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(OtlobRadius.xl),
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
                    index: i,
                    title: _steps[i],
                    note: _notes[i],
                    done:
                        i <= _currentStep &&
                        order.status != OrderStatus.cancelled,
                    current:
                        i == _currentStep &&
                        order.status == OrderStatus.processing,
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
              borderRadius: BorderRadius.circular(OtlobRadius.xl),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: <Widget>[
                _Row(label: 'Placed', value: _formatPlaced(order.placedAt)),
                const SizedBox(height: 10),
                // The food, by name, and where it is going.
                for (final item in order.items) ...<Widget>[
                  _Row(
                    label: item.quantity > 1
                        ? '${item.name} \u00d7 ${item.quantity}'
                        : item.name,
                    value: formatEgp(item.price),
                  ),
                  const SizedBox(height: 10),
                ],
                if (order.items.isEmpty) ...<Widget>[
                  _Row(label: 'Items', value: '${order.itemCount}'),
                  const SizedBox(height: 10),
                ],
                if (order.address != null) ...<Widget>[
                  _Row(label: 'Deliver to', value: order.address!.label),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      order.address!.line,
                      style: AppTextStyles.meta,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (order.deliveryType.isNotEmpty) ...<Widget>[
                  _Row(label: 'Delivery', value: order.deliveryType),
                  const SizedBox(height: 10),
                ],
                if (order.deliveryFee > 0) ...<Widget>[
                  _Row(
                    label: 'Delivery fee',
                    value: formatEgp(order.deliveryFee),
                  ),
                  const SizedBox(height: 10),
                ],
                _Row(label: 'Total', value: formatEgp(order.total)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(OtlobRadius.xl),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Need a hand?', style: AppTextStyles.cardTitle),
                const SizedBox(height: 6),
                Text(
                  'Send us order ${order.number} from Help & Support and we '
                  'will pick it up from there.',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context.push(AppRoutes.support),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryStrong,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Help & Support'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatPlaced(DateTime placedAt) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = placedAt.hour.toString().padLeft(2, '0');
    final minute = placedAt.minute.toString().padLeft(2, '0');
    return '${placedAt.day} ${months[placedAt.month - 1]} · $hour:$minute';
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.index,
    required this.title,
    required this.note,
    required this.done,
    required this.current,
    required this.last,
  });

  final int index;
  final String title;
  final String note;
  final bool done;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final dot = done ? AppColors.primary : AppColors.line;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Column(
          children: <Widget>[
            _DotPop(index: index, done: done, colour: dot),
            if (!last) _DrawnLine(index: index, done: done),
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

/// The step's dot: it lands with a short overshoot, one after the other down
/// the list, so the eye follows the order the delivery moves in.
class _DotPop extends StatefulWidget {
  const _DotPop({
    required this.index,
    required this.done,
    required this.colour,
  });

  final int index;
  final bool done;
  final Color colour;

  @override
  State<_DotPop> createState() => _DotPopState();
}

class _DotPopState extends State<_DotPop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppMotion.staggerAt(widget.index), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget dot = Container(
      width: 14,
      height: 14,
      margin: const EdgeInsets.only(top: 3),
      decoration: BoxDecoration(
        color: widget.done ? widget.colour : AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: widget.colour, width: 2),
      ),
    );
    if (AppMotion.reduced(context)) {
      return dot;
    }
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.press,
    );
    return ScaleTransition(scale: curved, child: dot);
  }
}

/// The line between two steps, drawn down to the current one over the slow
/// token. Its box keeps its full height, so nothing below it moves while it
/// draws.
class _DrawnLine extends StatefulWidget {
  const _DrawnLine({required this.index, required this.done});

  final int index;
  final bool done;

  @override
  State<_DrawnLine> createState() => _DrawnLineState();
}

class _DrawnLineState extends State<_DrawnLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppMotion.staggerAt(widget.index), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colour = widget.done ? AppColors.primarySoft : AppColors.line;
    if (AppMotion.reduced(context)) {
      return Container(width: 2, height: 38, color: colour);
    }
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.enter,
    );
    return SizedBox(
      width: 2,
      height: 38,
      child: Align(
        alignment: Alignment.topCenter,
        child: AnimatedBuilder(
          animation: curved,
          builder: (context, child) =>
              Container(width: 2, height: 38 * curved.value, color: colour),
        ),
      ),
    );
  }
}

/// Tracking for an order the shop holds.
///
/// The shop's record carries one status word and no stages, no timestamps per
/// stage and no rider: the four-step timeline this app used to draw was the
/// app's own invention, and it said more than the shop knows. So this screen
/// draws the shop's word and the order's own facts, and nothing else. When the
/// shop starts reporting progress, this is where it will appear.
class ShopOrderTrackingScreen extends StatelessWidget {
  const ShopOrderTrackingScreen({required this.order, super.key});

  final PlacedOrder order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceAlt,
        elevation: 0,
        title: Text('Order #${order.id}', style: AppTextStyles.cardTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                order.status.isEmpty ? 'No status from the shop' : order.status,
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: 8),
              Text(
                order.status.isEmpty
                    ? 'The shop did not send a status for this order.'
                    : 'The shop reports this order as ${order.status.toLowerCase()}. '
                          'It does not send the stages of an order, so none are '
                          'drawn here.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 18),
              Text(
                '${order.lines.fold<int>(0, (sum, line) => sum + line.quantity)} '
                '${order.lines.fold<int>(0, (sum, line) => sum + line.quantity) == 1 ? 'item' : 'items'} · ${formatEgp(order.total)}',
                style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
