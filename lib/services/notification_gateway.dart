import 'package:otlob_app/services/notification_repository.dart';

/// What the app asks of the notification feed, and nothing about Firestore.
///
/// Same reason as the session and the order store: the two controls that matter
/// on the notifications screen, marking one read and marking all read, had
/// never run in a test because the only implementation needed a database.
abstract interface class NotificationGateway {
  Stream<List<AppNotification>> watch(String uid);

  Future<void> markRead(String uid, String id);

  Future<void> markAllRead(String uid);

  Future<void> record(
    String uid, {
    required String orderNumber,
    required String status,
    required String title,
    required String body,
  });
}
