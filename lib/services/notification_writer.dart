import 'dart:async';

import '../models/app_settings.dart';
import '../models/order.dart';
import 'notification_repository.dart';
import 'order_repository.dart';
import 'profile_repository.dart';

/// Turns order events into notifications.
///
/// This build has no server, so the app is the sender: it watches the account's
/// own orders and writes one notification per event it sees, at the moment it
/// sees it. The first snapshot is a baseline and writes nothing, so signing in
/// to an account with history does not replay that history as news. After that,
/// an order that appears is "placed", and an order whose status moves is an
/// update.
///
/// The consequence, stated plainly in the README: an event that happens while
/// the app is closed is not notified, because nothing else is watching.
class NotificationWriter {
  NotificationWriter({
    required this.orders,
    required this.notifications,
    required this.profile,
  });

  final OrderRepository orders;
  final NotificationRepository notifications;
  final ProfileRepository profile;

  StreamSubscription<List<Order>>? _feed;
  final Map<String, String> _seen = <String, String>{};
  bool _baseline = true;
  String? _uid;

  void start(String uid) {
    if (_uid == uid) {
      return;
    }
    stop();
    _uid = uid;
    _baseline = true;
    _seen.clear();
    _feed = orders.watch(uid).listen(_onOrders, onError: (Object _) {});
  }

  void stop() {
    _feed?.cancel();
    _feed = null;
    _uid = null;
  }

  Future<void> _onOrders(List<Order> list) async {
    final String? uid = _uid;
    if (uid == null) {
      return;
    }
    if (_baseline) {
      for (final Order order in list) {
        _seen[order.number] = order.status.name;
      }
      _baseline = false;
      return;
    }
    final AppSettings settings = await profile.loadSettings(uid);
    if (!settings.orderUpdates) {
      for (final Order order in list) {
        _seen[order.number] = order.status.name;
      }
      return;
    }
    for (final Order order in list) {
      final String? previous = _seen[order.number];
      final String now = order.status.name;
      if (previous == now) {
        continue;
      }
      _seen[order.number] = now;
      final (String title, String body) = _copyFor(order, previous == null);
      try {
        await notifications.record(
          uid,
          orderNumber: order.number,
          status: now,
          title: title,
          body: body,
        );
      } on Object {
        // A failed write must not take the orders list down with it.
      }
    }
  }

  (String, String) _copyFor(Order order, bool placed) {
    if (placed) {
      return (
        'Order ${order.number} placed',
        '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'} · '
            '${order.deliveryType} · ${order.total} EGP',
      );
    }
    return switch (order.status) {
      OrderStatus.processing => (
        'Order ${order.number} is being prepared',
        'The kitchen has your order and has started on it.',
      ),
      OrderStatus.delivered => (
        'Order ${order.number} arrived',
        'Delivered. You can rate it from your order history.',
      ),
      OrderStatus.cancelled => (
        'Order ${order.number} was cancelled',
        'Nothing was charged for this order.',
      ),
    };
  }
}
