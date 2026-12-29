import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/order_card.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/scene/orders_empty_scene.dart';
import 'package:otlob_app/widgets/shimmer.dart';
import 'package:otlob_app/widgets/shop_session_notice.dart';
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
    // When the shop holds the orders, the shop's list is the list. The old
    // Firestore history is not merged into it: two histories stitched together
    // would be a story neither of them tells.
    if (ref.watch(apiSessionProvider) != null) {
      return const _ShopOrders();
    }
    final auth = ref.watch(authProvider);
    // The app knows the person and the shop does not: the shop stopped taking
    // the token, so the history is unknown rather than empty. Drawing the
    // screen for a customer who never ordered would tell somebody with orders
    // that his orders are gone, which is the same lie as a failed load reading
    // as "no orders yet".
    if (auth?.user != null && ref.watch(shopSessionLostProvider)) {
      return SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 18),
              child: PageTitle(title: 'My Orders'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ShopSessionNotice(
                onSignIn: () => context.go(AppRoutes.login),
              ),
            ),
          ],
        ),
      );
    }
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
        padding: const EdgeInsets.fromLTRB(
          20,
          18,
          20,
          26 + AppBottomNav.clearance,
        ),
        itemCount: 3,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            const ShimmerBox(height: 104, radius: 18),
      );
    } else if (orders.isEmpty) {
      // A ticket hanging over the dish they have not ordered yet: the same
      // material as the cart's empty screen, composed the other way round.
      body = OrdersEmptyScene(
        onBrowse: () => context.go(AppRoutes.explore),
      );
    } else {
      body = StaggeredListView(
        padding: const EdgeInsets.fromLTRB(
          20,
          0,
          20,
          26 + AppBottomNav.clearance,
        ),
        children: <Widget>[
          for (final Order order in orders)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrderCard(
                order: order,
                // The order has an address of its own, so the address bar
                // follows it and a reload lands on it.
                onTap: () => context.go(AppRoutes.orderInListPath(order.number)),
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

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[title, Expanded(child: body)],
      ),
    );
  }
}


/// The orders the shop holds for this account.
///
/// The API sends an id, a status, a date, the items and a total. It sends no
/// delivery breakdown and no subtotal, so this list shows what it sends and
/// nothing it would have to work out.
class _ShopOrders extends ConsumerWidget {
  const _ShopOrders();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(shopOrdersProvider);
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: PageTitle(title: 'Your Orders'),
          ),
          Expanded(
            child: orders.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) {
                // Two failures, two sentences. A 404 on this call means the
                // shop does not know the session any more - an expired or
                // missing token - and the way out is to sign in again, not to
                // try the same call harder. Everything else is a failure of
                // the request itself.
                final bool sessionLost = switch (error) {
                  ApiException(:final code) =>
                    code == 'notFound' || code == 'unauthorized',
                  _ => false,
                };
                return ErrorRetry(
                  subject: 'Your orders',
                  message: sessionLost
                      ? 'Sign in again to see your orders.'
                      : errorSentence(error, subject: 'your orders'),
                  onRetry: () => ref.invalidate(shopOrdersProvider),
                );
              },
              data: (list) {
                if (list.isEmpty) {
                  // The screen the design drew for a customer with no orders,
                  // not a stand-in with a different sentence.
                  return OrdersEmptyScene(
                    onBrowse: () => context.go(AppRoutes.explore),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 26 + AppBottomNav.clearance),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final order = list[index];
                    final items = order.lines.fold<int>(0, (sum, line) => sum + line.quantity);
                    // The card opens the order. It was a plain container with
                    // no gesture and no role, so the order list was a list of
                    // pictures of orders: there was no way in.
                    return Semantics(
                      button: true,
                      label: 'Order ${order.id}, ${order.status}',
                      child: GestureDetector(
                        onTap: () =>
                            context.go(AppRoutes.orderInListPath('${order.id}')),
                        child: Container(
                      padding: const EdgeInsets.all(16),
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
                                child: Text('Order ${order.id}', style: AppTextStyles.cardTitle),
                              ),
                              Text(order.status, style: AppTextStyles.meta),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$items ${items == 1 ? 'item' : 'items'} · ${formatEgp(order.total)}',
                            style: AppTextStyles.body,
                          ),
                        ],
                      ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
