import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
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

  /// The account the open subscription belongs to.
  ///
  /// Kept so a rebuild that finds a store or a session it did not have before
  /// starts the subscription, and so a different account replaces the old one
  /// instead of reading the previous person's history.
  String? _watching;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  /// Starts following the account's orders, if there is an account and a
  /// store to follow.
  ///
  /// Called from `initState` and again from `build`, because on a cold load
  /// the first frame is drawn before Firebase answers: the shell builds every
  /// tab at once, so this screen's `initState` runs while the store and the
  /// session are both still null. A subscription attempted only once, at that
  /// moment, never started at all, and the account's orders stayed invisible
  /// for the whole session: a person who placed an order yesterday read "No
  /// orders yet" until they restarted the app.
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
    final repository = ref.read(ordersProvider);
    final uid = ref.read(authProvider)?.user?.uid;
    if (repository == null || uid == null || uid == _watching) {
      return;
    }
    unawaited(_subscription?.cancel());
    _watching = uid;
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

  /// Throws away the open subscription and asks for a new one, for the retry
  /// button: the same account has to be listened to again after a failure.
  void _resubscribe() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _watching = null;
    _listen();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    // Firebase answers behind the first frame. When it does, the store and the
    // restored session arrive, and the list has to start following them
    // instead of staying on the nothing it drew before they existed.
    final ready = ref.watch(servicesReadyProvider).value;
    final uid = auth?.user?.uid;
    if (ready && uid != null && uid != _watching) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _listen();
        }
      });
    }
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
        subject: 'Your orders',
        message: _error!,
        onRetry: () {
          setState(() => _error = null);
          _resubscribe();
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
        eyebrow: 'Your orders',
        mark: NavMarkKind.orders,
        tint: OtlobColors.tintPeach,
        title: 'Your orders will live here',
        // Two different nothings: signed out, and signed in with no history.
        // The old branch tested whether Firebase was reachable, so a signed
        // out person on a working connection got the signed-in line.
        message: auth?.isSignedIn ?? false
            ? 'Place one and it waits here, with its status as the kitchen '
                  'moves on it.'
            : 'Sign in with GitHub and your orders will live here, on your '
                  'account.',
        // An empty state without an exit is a dead end: all three carry the
        // same action and the same words.
        actionLabel: 'Browse the menu',
        onAction: () => context.go(AppRoutes.explore),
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

    final Widget title = Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: PageTitle(
        title: 'My Orders',
        subtitle: orders.isEmpty
            ? null
            : '${orders.length} '
                  '${orders.length == 1 ? 'order' : 'orders'}',
      ),
    );

    // The empty state centres on the whole screen, with the title floating over
    // it, so it sits on the same baseline as the cart's and the notifications'
    // one. Centring it in the space left under the title put it a title's half
    // height lower than the other two.
    if (body is EmptyState) {
      return SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            Positioned.fill(child: body),
            Align(alignment: Alignment.topCenter, child: title),
          ],
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[title, Expanded(child: body)],
      ),
    );
  }
}
