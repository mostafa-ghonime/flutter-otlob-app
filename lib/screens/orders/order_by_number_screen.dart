import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/orders/order_tracking_screen.dart';
import 'package:otlob_app/services/order_gateway.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';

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
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _loading
                ? const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Order #${widget.number} is not on this account.',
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
