import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/app.dart';
import 'package:otlob_app/design_system/brand/splash_ground.dart';
import 'package:otlob_app/dev/cache_probe.dart';
import 'package:otlob_app/dev/capture_session.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/favourites_store.dart';
import 'package:otlob_app/services/launch_memory.dart';
import 'package:otlob_app/services/shop_session_store.dart';

/// No automatic retries, anywhere.
///
/// Riverpod retries a failed provider on its own, with a growing delay. Against
/// a host answering 500 that is a request every few seconds for as long as the
/// screen is open, and the screen never settles: it is loading again between
/// attempts, so the sentence and the Try again button never appear. A person
/// gets one request, one answer, and a retry when they ask for one.
Duration? noAutomaticRetry(int retryCount, Object error) => null;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  startCacheProbe();
  // The splash's ground is decoded before the first frame, so the first frame
  // Flutter draws already has the room in it rather than a dark hold.
  await SplashGround.warm();
  // The shop's session comes back before the first frame that could ask the
  // shop anything, so a reload does not read as an account with nothing on it.
  await ShopSessionStore.load();
  // Draw first, connect second. Waiting for Firebase before the first frame
  // meant a blank screen for as long as it took to answer, up to five seconds.
  // The app is built to run on the bundled catalog when the network is not
  // there, so it can open on that and switch over when Firebase arrives.
  // The documentation build takes the other path: it opens the capture
  // account's session before the first frame, so a capture is never a race
  // between the screenshot and the sign in. It is dead in any build made
  // without `STATE_HARNESS=true`.
  if (kCaptureSession) {
    // `?seed=` walks the launch paths a person actually takes: a device with no
    // account, a session on a device that has never seen the slides, and a
    // device that has. Capture builds only.
    final seed = Uri.base.queryParameters['seed'] ?? '';
    if (seed == 'signedout' || seed == 'signedout-returning') {
      if (seed == 'signedout-returning') {
        await LaunchMemory.markOnboardingSeen();
      }
      runApp(const ProviderScope(retry: noAutomaticRetry, child: OtlobApp()));
      return;
    }
    // A recording build: a session held in memory, no Firebase, so the clips
    // can walk the screens behind the sign-in gate. Dead in every shipped
    // build; it signs nobody in anywhere.
    AppServices.auth = CaptureAuth(
      user: const AppUser(
        uid: 'capture',
        displayName: 'Mostafa Ghonime',
        email: 'mostafa.ghonime@bite.app',
      ),
    );
    // A real-shaped account behind the session: three orders, one saved
    // address and two favourites, so a clip of the profile or the orders list
    // shows numbers instead of dashes. Held in memory, written nowhere.
    AppServices.orders = CaptureOrders();
    AppServices.profile = CaptureProfile();
    AppServices.notifications = CaptureNotifications();
    await FavouritesStore.writeRestaurants(<String>{'burger-house'});
    await FavouritesStore.writeProducts(<String>{'vanilla-latte'});
    AppServices.ready.value = true;
    if (seed == 'returning') {
      await LaunchMemory.markOnboardingSeen();
    }
  }
  // A recording build already holds its session in memory, so it does not go
  // looking for the capture account's credentials; a state build without that
  // session still signs in with them.
  if (kStateHarness && !kCaptureSession) {
    await AppServices.initialize().timeout(
      const Duration(seconds: 5),
      onTimeout: () {},
    );
    await _captureSession();
  }
  // Riverpod owns the state the screens read. The scope sits above the app so
  // nothing below it has to know the container exists, and it carries the
  // no-retry policy so no provider can quietly hammer a failing host.
  runApp(const ProviderScope(retry: noAutomaticRetry, child: OtlobApp()));
  if (!kStateHarness && !kCaptureSession) {
    unawaited(_startServices());
  }
}

/// Brings Firebase up behind the first frame.
///
/// The five second cap stays: a connection that has not answered by then is not
/// coming, and the app keeps the bundled menu.
Future<void> _startServices() async {
  await AppServices.initialize().timeout(
    const Duration(seconds: 5),
    onTimeout: () {},
  );
}

/// Opens the capture account's session for the documentation build only.
///
/// The address and password arrive as `--dart-define`, so no credential is
/// written into the repository, and this path is dead in any build made
/// without `STATE_HARNESS=true`.
Future<void> _captureSession() async {
  const email = String.fromEnvironment('CAP_EMAIL');
  const password = String.fromEnvironment('CAP_PASS');
  // The five second cap on start-up can expire before Firebase answers, so
  // the capture waits for the service instead of giving up on the first look.
  for (var i = 0; i < 40 && AppServices.auth == null; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  final auth = AppServices.auth;
  if (auth == null || email.isEmpty || password.isEmpty || auth.isSignedIn) {
    return;
  }
  final opened = await auth.signInWithEmail(email: email, password: password);
  debugPrint('capture session opened: $opened');
}
