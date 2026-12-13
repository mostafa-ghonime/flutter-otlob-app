import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_settings.dart';
import '../models/saved_address.dart';

/// The account's own document: display name, preferences, addresses and the
/// support requests it has sent.
///
/// One document, not four collections. The security rules let the owner read
/// and write `users/{uid}` and nothing else, so everything the profile screens
/// need lives on that document. Writes merge, so saving a switch never wipes
/// the addresses.
class ProfileRepository {
  ProfileRepository(this._db);

  final FirebaseFirestore _db;

  /// What was last read or written, per account. It keeps the screens instant
  /// and keeps the choices alive when the network is not there.
  static final Map<String, Map<String, dynamic>> _cache = <String, Map<String, dynamic>>{};

  /// True once a write has failed, so a screen can say the change is local.
  bool lastWriteFailed = false;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  Future<Map<String, dynamic>> load(String uid) async {
    final Map<String, dynamic>? cached = _cache[uid];
    if (cached != null) {
      return Map<String, dynamic>.of(cached);
    }
    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await _doc(uid).get();
      final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
      _cache[uid] = data;
      return Map<String, dynamic>.of(data);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> save(String uid, Map<String, dynamic> patch) async {
    _cache[uid] = <String, dynamic>{...?_cache[uid], ...patch};
    lastWriteFailed = false;
    try {
      await _doc(uid).set(patch, SetOptions(merge: true));
    } catch (_) {
      lastWriteFailed = true;
    }
  }

  Future<AppSettings> loadSettings(String uid) async =>
      AppSettings.fromMap((await load(uid))['settings'] as Map<String, dynamic>?);

  Future<void> saveSettings(String uid, AppSettings settings) =>
      save(uid, <String, dynamic>{'settings': settings.toMap()});

  Future<List<SavedAddress>> loadAddresses(String uid) async {
    final Object? raw = (await load(uid))['addresses'];
    if (raw is! List) {
      return const <SavedAddress>[];
    }
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((Map<dynamic, dynamic> item) => SavedAddress.fromMap(item.cast<String, dynamic>()))
        .toList(growable: false);
  }

  Future<void> saveAddresses(String uid, List<SavedAddress> addresses) => save(
        uid,
        <String, dynamic>{
          'addresses': addresses.map((SavedAddress address) => address.toMap()).toList(growable: false),
        },
      );

  Future<String> sendSupportRequest(
    String uid, {
    required String topic,
    required String message,
  }) async {
    final String ticket = 'SR-${DateTime.now().millisecondsSinceEpoch.remainder(9000) + 1000}';
    final List<Map<String, dynamic>> requests = <Map<String, dynamic>>[
      ...?(((await load(uid))['support'] as List<dynamic>?)?.whereType<Map<dynamic, dynamic>>().map(
        (Map<dynamic, dynamic> item) => item.cast<String, dynamic>(),
      )),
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

  Future<void> saveDisplayName(String uid, String name) =>
      save(uid, <String, dynamic>{'name': name});
}
