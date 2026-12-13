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
  await AppServices.initialize().timeout(
    const Duration(seconds: 5),
    onTimeout: () {},
  );
  if (kStateHarness) {
    await _captureSession();
  }
  runApp(const OtlobApp());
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
