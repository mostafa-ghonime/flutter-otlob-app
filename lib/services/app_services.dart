import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'package:otlob_app/firebase_options.dart';
import 'package:otlob_app/services/auth_gateway.dart';
import 'package:otlob_app/services/auth_service.dart';
import 'package:otlob_app/services/notification_gateway.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/services/order_gateway.dart';
import 'package:otlob_app/services/order_repository.dart';
import 'package:otlob_app/services/profile_gateway.dart';
import 'package:otlob_app/services/profile_repository.dart';

/// Everything the app talks to outside itself, built once at startup.
///
/// If Firebase cannot start (no network on a cold load, a blocked domain, a
/// build with no options) the app still runs: every field stays null, the
/// screens fall back to the bundled catalog, and [offline] tells the UI to say
/// so plainly instead of pretending the network is there.
class AppServices {
  AppServices._();

  static AuthGateway? auth;
  static OrderGateway? orders;
  static NotificationGateway? notifications;
  static ProfileGateway? profile;

  static bool _initialised = false;

  /// True once the attempt to start Firebase has finished, whichever way it
  /// went. The UI watches this so it can say something only after the attempt
  /// is over, never during the first moments of a fast connection.
  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);
  static String? _failure;

  /// True when the app is running on the bundled data only.
  static bool get offline => auth == null;

  /// Why Firebase did not start, for the one line the UI shows.
  static String? get failure => _failure;

  static Future<void> initialize() async {
    if (_initialised) {
      ready.value = true;
      return;
    }
    _initialised = true;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final firestore = FirebaseFirestore.instance;
      auth = AuthService(fb.FirebaseAuth.instance);
      orders = OrderRepository(firestore);
      notifications = NotificationRepository(firestore);
      profile = ProfileRepository(firestore);
    } on Object catch (error) {
      _failure = error.toString();
      debugPrint('Firebase did not start, running on bundled data: $error');
      auth = null;
      orders = null;
      notifications = null;
      profile = null;
    }
    ready.value = true;
  }
}
