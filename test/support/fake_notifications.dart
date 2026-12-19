import 'dart:async';

import 'package:otlob_app/services/notification_gateway.dart';
import 'package:otlob_app/services/notification_repository.dart';

/// A notification feed the test controls: it holds items, reports every call it
/// received, and reflects a read back into the list so the screen's rebuild can
/// be asserted rather than assumed.
class FakeNotifications implements NotificationGateway {
  FakeNotifications(this._items);

  List<AppNotification> _items;
  final List<String> calls = <String>[];
  final StreamController<List<AppNotification>> _controller =
      StreamController<List<AppNotification>>.broadcast();

  List<AppNotification> get items => _items;

  void _emit() {
    if (!_controller.isClosed) _controller.add(_items);
  }

  @override
  Stream<List<AppNotification>> watch(String uid) async* {
    yield _items;
    yield* _controller.stream;
  }

  @override
  Future<void> markRead(String uid, String id) async {
    calls.add('read:$id');
    _items = <AppNotification>[
      for (final item in _items)
        if (item.id == id)
          AppNotification(
            id: item.id,
            title: item.title,
            body: item.body,
            at: item.at,
            read: true,
          )
        else
          item,
    ];
    _emit();
  }

  @override
  Future<void> markAllRead(String uid) async {
    calls.add('all');
    _items = <AppNotification>[
      for (final item in _items)
        AppNotification(
          id: item.id,
          title: item.title,
          body: item.body,
          at: item.at,
          read: true,
        ),
    ];
    _emit();
  }

  @override
  Future<void> record(
    String uid, {
    required String orderNumber,
    required String status,
    required String title,
    required String body,
  }) async {
    calls.add('record:$orderNumber:$status');
  }
}
