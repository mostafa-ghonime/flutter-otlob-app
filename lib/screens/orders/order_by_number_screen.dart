import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/orders/order_tracking_screen.dart';
import 'package:otlob_app/services/order_gateway.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/catalog_photo.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// One order, found by the number in the address.
///
/// The tracking page used to be reachable only by pushing it with an Order
/// object in hand, so its address never changed and a reload lost it. Now the
/// order has an address of its own, and this screen is what a cold load of
/// that address lands on: it asks the account for its orders and shows the one
/// whose number matches. A number that is not on this account says so instead
/// of showing someone else's order.
class OrderByNumberScreen extends ConsumerStatefulWidget {
  const OrderByNumberScreen({required this.number, super.key});

  /// The number as it appears in the address, without the '#'.
  final String number;

  @override
  ConsumerState<OrderByNumberScreen> createState() =>
      _OrderByNumberScreenState();
}

class _OrderByNumberScreenState extends ConsumerState<OrderByNumberScreen> {
  Order? _order;
  bool _loading = true;
  StreamSubscription<List<Order>>? _subscription;
  Timer? _giveUp;

  bool _started = false;

  @override
  void initState() {
    super.initState();
    // A cold load of this address can arrive before Firebase has answered, so
    // the account is not there yet. Nothing is decided here: the screen starts
    // listening as soon as the account exists (see build).
    _giveUp = Timer(const Duration(seconds: 12), () {
      if (mounted && _loading && !_started) {
        setState(() => _loading = false);
      }
    });
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    _giveUp?.cancel();
    super.dispose();
  }

  /// Keeps listening until the order shows up.
  ///
  /// The first thing the account reports can be an empty local cache that the
  /// server's answer replaces a moment later. Taking the first emission said
  /// "not on this account" for an order that was there, so this waits for the
  /// answer that has it and gives up only after a few seconds.
  void _load(OrderGateway repository, String uid) {
    _started = true;
    final wanted = widget.number.replaceAll('#', '');
    _giveUp?.cancel();
    _giveUp = Timer(const Duration(seconds: 8), () {
      if (mounted && _loading) {
        setState(() => _loading = false);
      }
    });
    _subscription = repository.watch(uid).listen(
      (orders) {
        final found = orders
            .where((order) => order.number.replaceAll('#', '') == wanted)
            .toList(growable: false);
        if (found.isEmpty || !mounted) {
          return;
        }
        _giveUp?.cancel();
        setState(() {
          _order = found.first;
          _loading = false;
        });
      },
      onError: (Object _) {
        if (mounted) {
          setState(() => _loading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // The shop is the order's home now. A number that the shop answers for is
    // drawn from the shop's own record; the account's own store is only asked
    // when the shop has no session to ask with, which is the one case where
    // this screen has nothing better to go on.
    final shopId = int.tryParse(widget.number.replaceAll('#', ''));
    final hasShop = ref.watch(apiSessionProvider) != null;
    if (hasShop && shopId != null) {
      final answer = ref.watch(shopOrderProvider(shopId));
      final placed = answer.asData?.value;
      if (answer.isLoading) {
        return const Scaffold(
          backgroundColor: AppColors.surfaceAlt,
          body: Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        );
      }
      if (placed != null) {
        return _ShopOrderDetail(order: placed);
      }
      // The shop answered, and the answer was that it does not have this one.
      return _NotOnThisAccount(number: widget.number);
    }
    final repository = ref.watch(ordersProvider);
    final uid = ref.watch(authProvider)?.user?.uid;
    if (!_started && repository != null && uid != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_started) {
          _load(repository, uid);
        }
      });
    }
    final order = _order;
    if (order != null) {
      return OrderTrackingScreen(order: order);
    }
    return _NotOnThisAccount(
      number: widget.number,
      loading: _loading,
      signedIn: hasShop,
    );
  }
}

/// The one sentence this screen has for a number it cannot show, with the way
/// back to the list. One widget, so the two paths cannot word it differently.
class _NotOnThisAccount extends StatelessWidget {
  const _NotOnThisAccount({
    required this.number,
    this.loading = false,
    this.signedIn = true,
  });

  final String number;
  final bool loading;

  /// Whether the app has a shop session to ask with. Without one the sentence
  /// is "sign in", not "this order is not yours": the second is a claim about
  /// the order and the app has not asked anybody about it.
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: loading
                ? const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        signedIn
                            ? 'Order #$number is not on this account.'
                            : 'Sign in to see order #$number.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.cardTitle,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.orders),
                        child: const Text('Back to my orders'),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// One order, drawn from the shop's own record.
///
/// Every row here is a field the shop sent: the date it was placed, its status,
/// the lines with their pictures, the subtotal, the delivery method and what it
/// cost, the total, and the address it is going to. A field the record does not
/// carry is not drawn - nothing is worked out to fill a gap, because a subtotal
/// the app calculated is not the shop's subtotal.
class _ShopOrderDetail extends StatelessWidget {
  const _ShopOrderDetail({required this.order});

  final PlacedOrder order;

  @override
  Widget build(BuildContext context) {
    final address = order.address;
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceAlt,
        elevation: 0,
        title: Text('Order #${order.id}', style: AppTextStyles.cardTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
          children: <Widget>[
            if (order.status.isNotEmpty) _Fact(label: 'Status', value: order.status),
            if (order.placedAt != null)
              _Fact(label: 'Placed', value: _date(order.placedAt!)),
            const SizedBox(height: 14),
            for (final line in order.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 46,
                        height: 46,
                        child: CatalogPhoto(
                          url: line.pictureUrl,
                          width: 46,
                          height: 46,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${line.quantity} x ${line.name}',
                        style: AppTextStyles.body,
                      ),
                    ),
                    Text(formatEgp(line.price * line.quantity),
                        style: AppTextStyles.meta),
                  ],
                ),
              ),
            const Divider(height: 26),
            if (order.subTotal != null)
              _Fact(label: 'Subtotal', value: formatEgp(order.subTotal!)),
            if (order.deliveryMethod != null)
              _Fact(label: 'Delivery', value: order.deliveryMethod!),
            if (order.deliveryCost != null)
              _Fact(label: 'Delivery cost', value: formatEgp(order.deliveryCost!)),
            _Fact(label: 'Total', value: formatEgp(order.total), strong: true),
            if (address != null && !address.isEmpty) ...<Widget>[
              const Divider(height: 26),
              _Fact(
                label: 'Delivering to',
                value: <String>[
                  '${address.firstName} ${address.lastName}'.trim(),
                  address.street,
                  address.city,
                  address.country,
                ].where((part) => part.trim().isNotEmpty).join(', '),
              ),
            ],
            const SizedBox(height: 18),
            // The status the shop sends is one word and has no stages of its
            // own, so this opens the order's own state rather than a timeline
            // the shop never described.
            PrimaryButton(
              label: 'Track this order',
              onPressed: () => context.push(
                AppRoutes.orderTracking,
                extra: order,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _date(DateTime at) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${at.day}/${at.month}/${at.year} ${two(at.hour)}:${two(at.minute)}';
  }
}

/// One line of the order's own facts: a label and the shop's value.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(label, style: AppTextStyles.meta),
          ),
          Expanded(
            child: Text(
              value,
              style: strong
                  ? AppTextStyles.cardTitle.copyWith(fontSize: 15)
                  : AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
  }
}
