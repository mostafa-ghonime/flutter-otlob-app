import 'package:otlob_app/models/app_settings.dart';
import 'package:otlob_app/models/saved_address.dart';

/// What the app asks of the account document, and nothing about Firestore.
///
/// The same shape as [OrderGateway] and for the same reason: the profile, the
/// address book, the settings and the support form all read and write one
/// document, and while the only implementation needed a Firestore instance none
/// of them could run without a network. With this, a recording build can hold
/// the same document in memory, and a test can make a save fail.
abstract interface class ProfileGateway {
  /// True once a write has failed, so a screen can say the change is local.
  bool get lastWriteFailed;

  Future<Map<String, dynamic>> load(String uid);

  Future<void> save(String uid, Map<String, dynamic> patch);

  Future<AppSettings> loadSettings(String uid);

  Future<void> saveSettings(String uid, AppSettings settings);

  Future<List<SavedAddress>> loadAddresses(String uid);

  Future<void> saveAddresses(String uid, List<SavedAddress> addresses);

  Future<String> sendSupportRequest(
    String uid, {
    required String topic,
    required String message,
  });

  Future<void> saveDisplayName(String uid, String name);
}
