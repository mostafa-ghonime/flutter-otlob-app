import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../models/app_user.dart';

/// The signed-in account, and the two things the app does with it: sign in
/// with GitHub and sign out.
///
/// The rest of the app listens to this and never touches FirebaseAuth, so the
/// screens stay on models.
class AuthService extends ChangeNotifier {
  AuthService(this._auth) {
    _user = _map(_auth.currentUser);
    _subscription = _auth.authStateChanges().listen((fb.User? user) {
      _user = _map(user);
      _busy = false;
      notifyListeners();
    });
  }

  final fb.FirebaseAuth _auth;
  late final StreamSubscription<fb.User?> _subscription;
  AppUser? _user;
  bool _busy = false;
  String? _error;

  AppUser? get user => _user;
  bool get isSignedIn => _user != null;
  bool get busy => _busy;
  String? get error => _error;

  static AppUser? _map(fb.User? user) {
    if (user == null) {
      return null;
    }
    return AppUser(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      photoUrl: user.photoURL,
      provider: user.providerData.isEmpty ? null : user.providerData.first.providerId,
    );
  }

  /// Opens GitHub's own consent screen and returns once Firebase has a session.
  Future<bool> signInWithGitHub() async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final fb.GithubAuthProvider provider = fb.GithubAuthProvider()..addScope('read:user');
      if (kIsWeb) {
        await _auth.signInWithPopup(provider);
      } else {
        await _auth.signInWithProvider(provider);
      }
      return true;
    } on fb.FirebaseAuthException catch (error) {
      _error = _message(error);
      _busy = false;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'GitHub sign-in did not complete. Check the connection and try again.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  /// Renames the account in Firebase, so the new name survives a reload and
  /// shows up on every screen that reads [user].
  Future<bool> updateDisplayName(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    try {
      await _auth.currentUser?.updateDisplayName(trimmed);
      _user = _map(_auth.currentUser);
      notifyListeners();
      return true;
    } catch (_) {
      _error = 'The name could not be saved to the account.';
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  static String _message(fb.FirebaseAuthException error) {
    switch (error.code) {
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'The GitHub window closed before the sign-in finished.';
      case 'account-exists-with-different-credential':
        return 'That email already signs in another way. Use the same method as last time.';
      case 'operation-not-allowed':
        return 'GitHub sign-in is not enabled for this project yet.';
      case 'network-request-failed':
        return 'No connection. The app still works offline with the bundled menu.';
      default:
        return 'GitHub sign-in failed (${error.code}).';
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Hands the one [AuthService] to every screen below it.
class AuthScope extends InheritedNotifier<AuthService> {
  const AuthScope({required AuthService super.notifier, required super.child, super.key});

  /// The service, or null when Firebase did not start.
  static AuthService? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthScope>()?.notifier;
}
