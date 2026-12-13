import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'dev/state_harness.dart';
import 'services/app_services.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase starts before the first frame, but never holds the demo hostage:
  // if it has not answered in five seconds the app opens on the bundled
  // catalog and says so, instead of showing a blank page.
  // Draw first, connect second. Waiting for Firebase before the first frame
  // meant a blank screen for as long as it took to answer, up to five seconds.
  // The app is built to run on the bundled catalog when the network is not
  // there, so it can open on that and switch over when Firebase arrives.
  runApp(const OtlobApp());
  unawaited(_startServices());
}

/// Brings Firebase up behind the first frame.
///
/// The five second cap stays: a connection that has not answered by then is not
/// coming, and the app keeps the bundled menu. The capture build opens its
/// session here too, which is why it happens before the captures are taken
/// rather than before the app is drawn.
Future<void> _startServices() async {
  await AppServices.initialize().timeout(
    const Duration(seconds: 5),
    onTimeout: () {},
  );
  if (kStateHarness) {
    await _captureSession();
  }
}

/// Opens the capture account's session for the documentation build only.
///
/// The address and password arrive as `--dart-define`, so no credential is
/// written into the repository, and this path is dead in any build made
/// without `STATE_HARNESS=true`.
Future<void> _captureSession() async {
  const String email = String.fromEnvironment('CAP_EMAIL');
  const String password = String.fromEnvironment('CAP_PASS');
  // The five second cap on start-up can expire before Firebase answers, so
  // the capture waits for the service instead of giving up on the first look.
  for (int i = 0; i < 40 && AppServices.auth == null; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  final AuthService? auth = AppServices.auth;
  if (auth == null || email.isEmpty || password.isEmpty || auth.isSignedIn) {
    return;
  }
  final bool opened = await auth.signInWithEmail(email: email, password: password);
  debugPrint('capture session opened: $opened');
}
