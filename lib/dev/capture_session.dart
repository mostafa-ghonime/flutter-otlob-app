import 'dart:async';

import 'package:otlob_app/models/app_settings.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/saved_address.dart';
import 'package:otlob_app/services/auth_gateway.dart';
import 'package:otlob_app/services/notification_gateway.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/services/order_gateway.dart';
import 'package:otlob_app/services/profile_gateway.dart';

/// A session that exists only for a recording build.
///
/// The clips of the screens behind the sign-in gate are taken from the running
/// web build, and the gate is real: without a session every URL lands on the
/// login screen. This holds a signed-in account in memory so the documentation
/// build can walk the app, exactly as `STATE_HARNESS` does for the screenshots.
///
/// It is dead in every build made without `--dart-define=CAPTURE_SESSION=true`,
/// and it never touches the real project: it stores nothing and signs nobody
/// in anywhere.
class CaptureAuth extends AuthGateway {
  CaptureAuth({required AppUser user}) : _user = user;

  AppUser? _user;
  String? _error;
  final bool _busy = false;

  @override
  AppUser? get user => _user;

  @override
  bool get isSignedIn => _user != null;

  @override
  bool get busy => _busy;

  @override
  String? get error => _error;

  @override
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async => isSignedIn;

  @override
  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async => isSignedIn;

  @override
  Future<bool> signInWithGitHub() async => isSignedIn;

  @override
  Future<String?> sendPasswordReset(String email) async => null;

  @override
  Future<bool> updateDisplayName(String name) async {
    final current = _user;
    if (current == null) {
      return false;
    }
    _user = AppUser(
      uid: current.uid,
      displayName: name,
      email: current.email,
      photoUrl: current.photoUrl,
      provider: current.provider,
    );
    notifyListeners();
    return true;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }
}

/// The account's own document, held in memory for a recording build.
///
/// A clip of the profile with no orders and no address reads as broken data on
/// the one screen that is meant to prove the app works, so the recording build
/// holds a small, real-shaped account instead: one saved address, a display
/// name, and nothing that writes anywhere. Dead in every shipped build.
class CaptureProfile implements ProfileGateway {
  CaptureProfile({List<SavedAddress>? addresses})
    : _addresses = <SavedAddress>[
        ...?addresses,
        const SavedAddress(
          id: 'home',
          label: 'Home',
          line: '14 El-Nasr Street, Nasr City, Cairo',
          phone: '+20 111 456 2984',
          isDefault: true,
        ),
      ];

  final List<SavedAddress> _addresses;
  final Map<String, dynamic> _document = <String, dynamic>{};

  @override
  bool lastWriteFailed = false;

  @override
  Future<Map<String, dynamic>> load(String uid) async =>
      Map<String, dynamic>.of(_document);

  @override
  Future<void> save(String uid, Map<String, dynamic> patch) async {
    _document.addAll(patch);
  }

  @override
  Future<AppSettings> loadSettings(String uid) async => AppSettings.fromMap(
    _document['settings'] as Map<String, dynamic>?,
  );

  @override
  Future<void> saveSettings(String uid, AppSettings settings) =>
      save(uid, <String, dynamic>{'settings': settings.toMap()});

  @override
  Future<List<SavedAddress>> loadAddresses(String uid) async =>
      List<SavedAddress>.unmodifiable(_addresses);

  @override
  Future<void> saveAddresses(String uid, List<SavedAddress> addresses) async {
    _addresses
      ..clear()
      ..addAll(addresses);
  }

  @override
  Future<String> sendSupportRequest(
    String uid, {
    required String topic,
    required String message,
  }) async => 'SR-1042';

  @override
  Future<void> saveDisplayName(String uid, String name) =>
      save(uid, <String, dynamic>{'name': name});
}

/// The order store, held in memory for a recording build: three orders on the
/// capture account, in the states the orders screen draws. Dead in every
/// shipped build.
class CaptureOrders implements OrderGateway {
  CaptureOrders({List<Order>? orders}) : _orders = orders ?? _seed();

  static List<Order> _seed() => <Order>[
    Order(
      number: '1042',
      placedAt: DateTime(2026, 12, 21, 20, 15),
      status: OrderStatus.delivered,
      itemCount: 3,
      deliveryType: 'Delivery',
      total: 285,
      photos: const <String>[
        'assets/imagery/products/treated/vanilla-latte.jpg',
        'assets/imagery/products/treated/cappuccino.jpg',
      ],
      vendor: 'Costa Coffee',
    ),
    Order(
      number: '1039',
      placedAt: DateTime(2026, 12, 18, 13, 40),
      status: OrderStatus.delivered,
      itemCount: 2,
      deliveryType: 'Delivery',
      total: 190,
      photos: const <String>[
        'assets/imagery/products/treated/matcha-latte.jpg',
      ],
      vendor: 'Costa Coffee',
    ),
    Order(
      number: '1031',
      placedAt: DateTime(2026, 12, 11, 19, 5),
      status: OrderStatus.cancelled,
      itemCount: 1,
      deliveryType: 'Pickup',
      total: 95,
      photos: const <String>['assets/imagery/products/treated/mocha.jpg'],
      vendor: 'Costa Coffee',
    ),
  ];

  final List<Order> _orders;

  @override
  Future<String> place(String uid, Order order) async {
    _orders.add(order);
    return order.number;
  }

  @override
  Stream<List<Order>> watch(String uid) =>
      Stream<List<Order>>.value(List<Order>.unmodifiable(_orders));
}

/// The update feed, held in memory for a recording build: the messages the
/// three seeded orders would have produced, plus one the kitchen sent before
/// them, in the two groups the screen draws (today and earlier). Dead in every
/// shipped build.
class CaptureNotifications implements NotificationGateway {
  CaptureNotifications() : _items = _seed();

  static List<AppNotification> _seed() {
    final now = DateTime.now();
    DateTime today(int hours, int minutes) =>
        DateTime(now.year, now.month, now.day, hours, minutes);
    return <AppNotification>[
      AppNotification(
        id: 'n-4',
        title: 'Order 1042 is on its way',
        body: 'The courier picked it up and is heading to you.',
        at: today(20, 12),
        read: false,
        kind: 'on_the_way',
      ),
      AppNotification(
        id: 'n-3',
        title: 'Order 1042 is being prepared',
        body: 'Costa Coffee started your order.',
        at: today(19, 55),
        read: false,
        kind: 'preparing',
      ),
      AppNotification(
        id: 'n-2',
        title: 'Order 1039 delivered',
        body: 'Left at the door, as asked. Enjoy it.',
        at: today(13, 52),
        read: true,
        kind: 'delivered',
      ),
      AppNotification(
        id: 'n-1',
        title: 'Order 1031 was cancelled',
        body: 'The amount was returned to the card it was paid with.',
        at: now.subtract(const Duration(days: 2, hours: 3)),
        read: true,
        kind: 'cancelled',
      ),
      AppNotification(
        id: 'n-0',
        title: 'A new kitchen near you',
        body: 'Burger House now delivers to your address.',
        at: now.subtract(const Duration(days: 6)),
        read: true,
        kind: 'news',
      ),
    ];
  }

  final List<AppNotification> _items;

  /// One feed, kept open: marking an update read has to show on the screen the
  /// way the real listener does, and a value stream would deliver the first
  /// list and then go quiet.
  final StreamController<List<AppNotification>> _feed =
      StreamController<List<AppNotification>>.broadcast();

  void _emit() {
    if (!_feed.isClosed) {
      _feed.add(List<AppNotification>.unmodifiable(_items));
    }
  }

  AppNotification _read(AppNotification item) => AppNotification(
    id: item.id,
    title: item.title,
    body: item.body,
    at: item.at,
    read: true,
    kind: item.kind,
  );

  @override
  Stream<List<AppNotification>> watch(String uid) {
    scheduleMicrotask(_emit);
    return _feed.stream;
  }

  @override
  Future<void> markRead(String uid, String id) async {
    final at = _items.indexWhere((item) => item.id == id);
    if (at < 0 || _items[at].read) {
      return;
    }
    _items[at] = _read(_items[at]);
    _emit();
  }

  @override
  Future<void> markAllRead(String uid) async {
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].read) {
        _items[i] = _read(_items[i]);
      }
    }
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
    _items.insert(
      0,
      AppNotification(
        id: 'n-${_items.length + 10}',
        title: title,
        body: body,
        at: DateTime.now(),
        read: false,
      ),
    );
    _emit();
  }
}
