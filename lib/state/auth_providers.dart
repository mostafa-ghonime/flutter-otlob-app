import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_gateway.dart';
import 'package:otlob_app/services/notification_gateway.dart';
import 'package:otlob_app/services/order_gateway.dart';
import 'package:otlob_app/services/profile_repository.dart';

/// Firebase comes up behind the first frame. This flips when it has answered,
/// so anything that depends on the services rebuilds at that moment instead of
/// staying on the null it read at startup.
final ChangeNotifierProvider<ValueNotifier<bool>> servicesReadyProvider =
    ChangeNotifierProvider<ValueNotifier<bool>>((ref) {
      // A notifier of its own that follows the app's, so disposing this
      // provider never disposes the one the app owns.
      final ready = ValueNotifier<bool>(AppServices.ready.value);
      void follow() => ready.value = AppServices.ready.value;
      AppServices.ready.addListener(follow);
      // The provider disposes its own notifier; this only unhooks the app's.
      ref.onDispose(() => AppServices.ready.removeListener(follow));
      return ready;
    });

/// The session service, from the container instead of from an inherited
/// widget. Null until Firebase answers, which is the state the screens already
/// handle: they show the signed out view until there is a session.
final ChangeNotifierProvider<AuthGateway?> authProvider =
    ChangeNotifierProvider<AuthGateway?>((ref) {
      ref.watch(servicesReadyProvider);
      return AppServices.auth;
    });

/// The order store, the feed and the profile, read from the container for the
/// same reason the session is: a screen asks the container for what it needs
/// instead of reaching for a global, and a test can put something else there.
final Provider<OrderGateway?> ordersProvider = Provider<OrderGateway?>((ref) {
  ref.watch(servicesReadyProvider);
  return AppServices.orders;
});

final Provider<NotificationGateway?> notificationsProvider =
    Provider<NotificationGateway?>((ref) {
      ref.watch(servicesReadyProvider);
      return AppServices.notifications;
    });

final Provider<ProfileRepository?> profileProvider =
    Provider<ProfileRepository?>((ref) {
      ref.watch(servicesReadyProvider);
      return AppServices.profile;
    });
