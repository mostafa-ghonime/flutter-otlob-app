import 'package:flutter/foundation.dart';

import 'package:otlob_app/models/app_user.dart';

/// Everything the app asks of a session, and nothing about how one is made.
///
/// The screens, the router's gate and the profile all talk to this, so the
/// Firebase implementation is one implementation rather than the definition.
/// That is what lets a test walk the real path a person walks, sign in
/// included, without a network or a Firebase project, and it is why the
/// production code has no branch anywhere that says "unless this is a test".
abstract class AuthGateway extends ChangeNotifier {
  /// The signed-in account, or null when there is nobody.
  AppUser? get user;

  /// True when there is a session. Read from the session itself, never from a
  /// copy of it.
  bool get isSignedIn;

  /// True while a request is in flight, so a button can show it.
  bool get busy;

  /// The sentence the last failure left behind, in words a person reads.
  String? get error;

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  });

  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  });

  /// GitHub's own consent screen, then a session.
  Future<bool> signInWithGitHub();

  /// Null when the mail went out, or the sentence to show when it did not.
  Future<String?> sendPasswordReset(String email);

  Future<bool> updateDisplayName(String name);

  Future<void> signOut();
}
