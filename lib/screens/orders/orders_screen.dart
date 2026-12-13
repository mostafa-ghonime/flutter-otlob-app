import 'dart:async';

import 'package:flutter/material.dart';

import '../../app.dart';
import '../../dev/state_harness.dart';
import '../../models/order.dart';
import '../../services/app_services.dart';
import '../../services/auth_service.dart';
import '../../services/order_repository.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../widgets/order_card.dart';
import '../../widgets/page_title.dart';
import 'order_tracking_screen.dart';
import '../../widgets/staggered_list_view.dart';

/// Order history: the account's real orders from Firestore, newest first,
/// followed by the ones placed in this session and the two the design draws.
///
/// Signed out, or with no network, the list still renders from what the app
/// already knows, and the screen says which of the three it is showing.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  StreamSubscription<List<Order>>? _subscription;
  List<Order> _fromFirestore = const <Order>[];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    final String? forced = forcedState('orders');
    if (forced == 'loading') {
      setState(() => _loading = true);
      return;
    }
    if (forced == 'error') {
      setState(() {
        _loading = false;
        _error = 'Orders could not be reached just now.';
      });
      return;
    }
    if (forced == 'empty') {
      setState(() {
        _loading = false;
        _fromFirestore = const <Order>[];
      });
      return;
    }
    final OrderRepository? repository = AppServices.orders;
    final String? uid = AppServices.auth?.user?.uid;
    if (repository == null || uid == null) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    _subscription = repository.watch(uid).listen(
      (List<Order> orders) {
        if (mounted) {
          setState(() {
            _fromFirestore = orders;
            _loading = false;
          });
        }
      },
      onError: (Object error) {
        if (mounted) {
          setState(() {
            _error = 'Could not load your orders just now.';
            _loading = false;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthService? auth = AuthScope.maybeOf(context);
    // An order placed in this session is also written to the account, so both
    // lists can hold the same order. Merge on the order number, newest first,
    // so a person sees each order once and the newest one at the top.
    final Map<String, Order> byNumber = <String, Order>{};
    for (final Order order in <Order>[
      ...CartScope.of(context).placedOrders,
      ..._fromFirestore,
    ]) {
      byNumber.putIfAbsent(order.number, () => order);
    }
    final List<Order> orders = byNumber.values.toList()
      ..sort((Order a, Order b) => b.placedAt.compareTo(a.placedAt));

    if (_error != null) {
      return SafeArea(
        bottom: false,
        child: ErrorRetry(
          message: _error!,
          onRetry: () {
            setState(() => _error = null);
            _subscription?.cancel();
            _listen();
          },
        ),
      );
    }

    if (orders.isEmpty && _loading) {
      return const SafeArea(bottom: false, child: Center(child: CircularProgressIndicator()));
    }

    if (orders.isEmpty) {
      return SafeArea(
        bottom: false,
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No orders yet',
          message: auth == null
              ? 'Sign in with GitHub and your orders will live here, on your account.'
              : 'Your first order will show up here with its live status.',
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: StaggeredListView(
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
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => OrderTrackingScreen(order: order),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
