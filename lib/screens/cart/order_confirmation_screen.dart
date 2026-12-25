import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The moment the order exists.
///
/// The mark arrives here, in its short form, because this is the one screen
/// after the splash where the app is allowed to make a small ceremony out of
/// itself: something was just committed. The rest of the page is the receipt,
/// in the order a person checks it: what, how many, how much, what next.
///
/// The block is centred and the buttons sit under it, not pinned to the floor
/// of the screen. Pinning them left a third of the page dead between the
/// receipt and the actions, which is the opposite of what a receipt should
/// feel like.
class OrderConfirmationScreen extends ConsumerWidget {
  const OrderConfirmationScreen({this.order, super.key});

  final Order? order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placed = order;
    // An order placed without a session lives in this session only, so the
    // screen says so in the sentence it already prints instead of leaving the
    // person to find out when they reopen the app.
    final signedIn = ref.watch(authProvider)?.isSignedIn ?? false;
    final sentence = placed == null
        ? 'Your order is on its way to the kitchen.'
        : signedIn
        ? 'Order ${placed.number} is with ${placed.vendor}. '
              'You can follow it from your orders.'
        : 'Order ${placed.number} is with ${placed.vendor}. '
              'It is on your orders screen until you close the app; '
              'sign in to keep it.';
    return Scaffold(
      backgroundColor: OtlobColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const OtlobLogoArrival(size: LogoSize.hero, loop: false),
                  const SizedBox(height: 26),
                  const Text(
                    'Order placed',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.screenTitle,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    // The store is in the sentence, because the order belongs
                    // to one store: that is what the cart enforces.
                    sentence,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMuted,
                  ),
                  if (placed != null) ...<Widget>[
                    const SizedBox(height: 24),
                    _ReceiptCard(order: placed),
                  ],
                  const SizedBox(height: 24),
                  PrimaryButton(
                    // The label says what the button does. It opened the orders
                    // list while it read "Track this order", and there is no
                    // separate tracking screen to send it to: the order's own
                    // page is the order, so the list is where this goes.
                    label: 'See my orders',
                    onPressed: () => context.go(AppRoutes.orders),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: 'Keep shopping',
                    tone: ButtonTone.ghost,
                    shadow: false,
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: <Widget>[
          _Line(label: 'Order', value: order.number),
          const SizedBox(height: 10),
          // What was ordered, by name, not a count of things: the receipt
          // used to say "Items 1" and leave the person to remember what the
          // one item was.
          for (final item in order.items) ...<Widget>[
            _Line(
              label: item.quantity > 1
                  ? '${item.name} \u00d7 ${item.quantity}'
                  : item.name,
              value: formatEgp(item.price),
            ),
            const SizedBox(height: 10),
          ],
          if (order.items.isEmpty) ...<Widget>[
            _Line(label: 'Items', value: '${order.itemCount}'),
            const SizedBox(height: 10),
          ],
          // No delivery speed is offered, so none is printed: this line used
          // to read "Delivery Express" for a choice the customer never made.
          if (order.deliveryType.isNotEmpty) ...<Widget>[
            _Line(label: 'Delivery', value: order.deliveryType),
            const SizedBox(height: 12),
          ],
          // Money the customer is charged gets a line of its own. Removing
          // the invented "Express" speed took the fee off the receipt with
          // it, and the lines above then did not add up to the total. A free
          // delivery prints nothing rather than a row of zero.
          if (order.deliveryFee > 0) ...<Widget>[
            _Line(
              label: 'Delivery fee',
              value: formatEgp(order.deliveryFee),
            ),
            const SizedBox(height: 10),
          ],
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 12),
          _Line(label: 'Total', value: formatEgp(order.total), strong: true),
          if (order.address != null) ...<Widget>[
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.line),
            const SizedBox(height: 12),
            _Line(
              label: 'Deliver to',
              value: order.address!.label,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                order.address!.line,
                style: AppTextStyles.bodyMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? AppTextStyles.cardTitle : AppTextStyles.bodyMuted;
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}
