import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/order_card.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/shimmer.dart';
import 'package:otlob_app/widgets/staggered_list_view.dart';

/// Order history: the account's real orders from Firestore, newest first,
/// followed by the ones placed in this session and the two the design draws.
///
/// Signed out, or with no network, the list still renders from what the app
/// already knows, and the screen says which of the three it is showing.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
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
    final forced = forcedState('orders');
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
    final repository = ref.watch(ordersProvider);
    final uid = ref.watch(authProvider)?.user?.uid;
    if (repository == null || uid == null) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    _subscription = repository
        .watch(uid)
        .listen(
          (orders) {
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
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    // An order placed in this session is also written to the account, so both
    // lists can hold the same order. Merge on the order number, newest first,
    // so a person sees each order once and the newest one at the top.
    final byNumber = <String, Order>{};
    for (final order in <Order>[
      ...ref.watch(cartProvider).placedOrders,
      ..._fromFirestore,
    ]) {
      byNumber.putIfAbsent(order.number, () => order);
    }
    final orders = byNumber.values.toList()
      ..sort((a, b) => b.placedAt.compareTo(a.placedAt));

    // The title stays on every state. A person who lands on a failure or a
    // wait still needs to know which page they are on.
    final Widget body;
    if (_error != null) {
      body = ErrorRetry(
        message: _error!,
        onRetry: () {
          setState(() => _error = null);
          unawaited(_subscription?.cancel());
          _listen();
        },
      );
    } else if (orders.isEmpty && _loading) {
      // The same wait the other screens show: blocks where the cards will be,
      // so the page keeps its shape instead of collapsing to a spinner.
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
        itemCount: 3,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            const ShimmerBox(height: 104, radius: 18),
      );
    } else if (orders.isEmpty) {
      body = EmptyState(
        title: 'No orders yet',
        // Two different nothings: signed out, and signed in with no history.
        // The old branch tested whether Firebase was reachable, so a signed
        // out person on a working connection got the signed-in line.
        message: auth?.isSignedIn ?? false
            ? 'No orders yet. Your first one will show up here with its live '
                  'status.'
            : 'Sign in with GitHub and your orders will live here, on your '
                  'account.',
      );
    } else {
      body = StaggeredListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
        children: <Widget>[
          for (final Order order in orders)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrderCard(
                order: order,
                onTap: () =>
                    context.push(AppRoutes.orderTracking, extra: order),
              ),
            ),
          const SizedBox(height: 6),
        ],
      );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: PageTitle(
              title: 'My Orders',
              subtitle: orders.isEmpty
                  ? null
                  : '${orders.length} '
                        '${orders.length == 1 ? 'order' : 'orders'}',
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
