import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:otlob_app/models/app_settings.dart';
import 'package:otlob_app/models/saved_address.dart';
import 'package:otlob_app/services/profile_gateway.dart';

/// The account's own document: display name, preferences, addresses and the
/// support requests it has sent.
///
/// One document, not four collections. The security rules let the owner read
/// and write `users/{uid}` and nothing else, so everything the profile screens
/// need lives on that document. Writes merge, so saving a switch never wipes
/// the addresses.
class ProfileRepository implements ProfileGateway {
  ProfileRepository(this._db);

  final FirebaseFirestore _db;

  /// What was last read or written, per account. It keeps the screens instant
  /// and keeps the choices alive when the network is not there.
  static final Map<String, Map<String, dynamic>> _cache =
      <String, Map<String, dynamic>>{};

  /// True once a write has failed, so a screen can say the change is local.
  @override
  bool lastWriteFailed = false;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<Map<String, dynamic>> load(String uid) async {
    final cached = _cache[uid];
    if (cached != null) {
      return Map<String, dynamic>.of(cached);
    }
    try {
      final snapshot = await _doc(uid).get();
      final data = snapshot.data() ?? <String, dynamic>{};
      _cache[uid] = data;
      return Map<String, dynamic>.of(data);
    } on Object catch (_) {
      return <String, dynamic>{};
    }
  }

  @override
  Future<void> save(String uid, Map<String, dynamic> patch) async {
    _cache[uid] = <String, dynamic>{...?_cache[uid], ...patch};
    lastWriteFailed = false;
    try {
      await _doc(uid).set(patch, SetOptions(merge: true));
    } on Object catch (_) {
      lastWriteFailed = true;
    }
  }

  @override
  Future<AppSettings> loadSettings(String uid) async => AppSettings.fromMap(
    (await load(uid))['settings'] as Map<String, dynamic>?,
  );

  @override
  Future<void> saveSettings(String uid, AppSettings settings) =>
      save(uid, <String, dynamic>{'settings': settings.toMap()});

  @override
  Future<List<SavedAddress>> loadAddresses(String uid) async {
    final Object? raw = (await load(uid))['addresses'];
    if (raw is! List) {
      return const <SavedAddress>[];
    }
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((item) => SavedAddress.fromMap(item.cast<String, dynamic>()))
        .toList(growable: false);
  }

  @override
  Future<void> saveAddresses(String uid, List<SavedAddress> addresses) =>
      save(uid, <String, dynamic>{
        'addresses': addresses
            .map((address) => address.toMap())
            .toList(growable: false),
      });

  @override
  Future<String> sendSupportRequest(
    String uid, {
    required String topic,
    required String message,
  }) async {
    final ticket =
        'SR-${DateTime.now().millisecondsSinceEpoch.remainder(9000) + 1000}';
    final requests = <Map<String, dynamic>>[
      ...?(((await load(uid))['support'] as List<dynamic>?)
          ?.whereType<Map<dynamic, dynamic>>()
          .map((item) => item.cast<String, dynamic>())),
      <String, dynamic>{
        'ticket': ticket,
        'topic': topic,
        'message': message,
        'sentAt': DateTime.now().toIso8601String(),
      },
    ];
    await save(uid, <String, dynamic>{'support': requests});
    return ticket;
  }

  @override
  Future<void> saveDisplayName(String uid, String name) =>
      save(uid, <String, dynamic>{'name': name});
}
