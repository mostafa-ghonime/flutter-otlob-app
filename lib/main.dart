import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'dev/state_harness.dart';
import 'services/app_services.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw first, connect second. Waiting for Firebase before the first frame
  // meant a blank screen for as long as it took to answer, up to five seconds.
  // The app is built to run on the bundled catalog when the network is not
  // there, so it can open on that and switch over when Firebase arrives.
  // The documentation build takes the other path: it opens the capture
  // account's session before the first frame, so a capture is never a race
  // between the screenshot and the sign in. It is dead in any build made
  // without `STATE_HARNESS=true`.
  if (kStateHarness) {
    await AppServices.initialize().timeout(
      const Duration(seconds: 5),
      onTimeout: () {},
    );
    await _captureSession();
  }
  runApp(const OtlobApp());
  if (!kStateHarness) {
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
