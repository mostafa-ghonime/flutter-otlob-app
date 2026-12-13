import 'package:cloud_firestore/cloud_firestore.dart';

/// One line in the in-app notification list.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    required this.read,
  });

  final String id;
  final String title;
  final String body;
  final DateTime at;
  final bool read;
}

/// Order updates, read from the account's own documents.
///
/// These are in-app notifications, driven by Firestore listeners: they arrive
/// while the app is open, with no push service involved. A document written to
/// `users/{uid}/notifications` shows up here, and the bell counts the unread
/// ones.
class NotificationRepository {
  NotificationRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _feed(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  Stream<List<AppNotification>> watch(String uid) {
    return _feed(uid).orderBy('createdAt', descending: true).limit(20).snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
            final Map<String, dynamic> data = doc.data();
            final Object? created = data['createdAt'];
            return AppNotification(
              id: doc.id,
              title: (data['title'] as String?) ?? 'Order update',
              body: (data['body'] as String?) ?? '',
              at: created is Timestamp ? created.toDate() : DateTime.now(),
              read: (data['read'] as bool?) ?? false,
            );
          }).toList(growable: false),
        );
  }

  Future<void> markRead(String uid, String id) =>
      _feed(uid).doc(id).set(<String, dynamic>{'read': true}, SetOptions(merge: true));
}
