import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';

import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/services/auth_gateway.dart';

/// The Firebase implementation of [AuthGateway].
///
/// The rest of the app listens to the gateway and never touches FirebaseAuth,
/// so the screens stay on models and a test can replace this whole class.
class AuthService extends AuthGateway {
  AuthService(this._auth) {
    _subscription = _auth.authStateChanges().listen((user) {
      _busy = false;
      notifyListeners();
    });
  }

  final fb.FirebaseAuth _auth;
  late final StreamSubscription<fb.User?> _subscription;
  bool _busy = false;
  String? _error;

  /// Read straight from the session, never from a copy of it.
  ///
  /// The auth state stream re-emits while a sign up is still finishing, and one
  /// of those emissions can carry a null user for a moment after the account
  /// already exists. A cached copy turned that moment into "nobody is signed
  /// in", which sent a person who had just signed up back to the login screen.
  /// `currentUser` is set the instant the credential resolves and cleared the
  /// instant it goes away, so it cannot disagree with the session.
  @override
  AppUser? get user => _map(_auth.currentUser);
  @override
  bool get isSignedIn => _auth.currentUser != null;
  @override
  bool get busy => _busy;
  @override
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
      provider: user.providerData.isEmpty
          ? null
          : user.providerData.first.providerId,
    );
  }

  /// Opens GitHub's own consent screen and returns once Firebase has a session.
  @override
  Future<bool> signInWithGitHub() async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final provider = fb.GithubAuthProvider()..addScope('read:user');
      if (kIsWeb) {
        try {
          await _auth.signInWithPopup(provider);
        } on fb.FirebaseAuthException catch (error) {
          // A blocked popup is not a failure the person can read: the browser
          // stopped the window before GitHub ever saw them. Redirecting is the
          // same sign-in down a road the browser cannot block.
          if (error.code != 'popup-blocked') rethrow;
          await _auth.signInWithRedirect(provider);
          return true;
        }
      } else {
        await _auth.signInWithProvider(provider);
      }
      // A GitHub account that hides its email gives Firebase a session with no
      // address, which every screen downstream would then have to tolerate. It
      // is refused here, at the door, with a sentence that says what to do.
      if (_auth.currentUser?.email == null) {
        await _auth.signOut();
        _error =
            'GitHub did not share an email address. Make an email public on '
            'GitHub, or sign in with email instead.';
        _busy = false;
        notifyListeners();
        return false;
      }
      _busy = false;
      notifyListeners();
      return true;
    } on fb.FirebaseAuthException catch (error) {
      _error = _message(error);
      _busy = false;
      notifyListeners();
      return false;
    } on Object catch (_) {
      _error =
          'GitHub sign-in did not complete. Check the connection and try again.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  /// Renames the account in Firebase, so the new name survives a reload and
  /// shows up on every screen that reads [user].
  @override
  Future<bool> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    try {
      await _auth.currentUser?.updateDisplayName(trimmed);
      notifyListeners();
      return true;
    } on Object catch (_) {
      _error = 'The name could not be saved to the account.';
      notifyListeners();
      return false;
    }
  }

  /// Creates the account in Firebase, names it, and writes its user document.
  ///
  /// The document is what the profile screen reads back on the next sign in,
  /// so the name survives even when the provider carries none.
  @override
  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        final trimmed = name.trim();
        if (trimmed.isNotEmpty) {
          await user.updateDisplayName(trimmed);
        }
        await _writeUserDocument(user, name: trimmed, phone: phone);
      }
      _busy = false;
      notifyListeners();
      return true;
    } on fb.FirebaseAuthException catch (error) {
      _error = _emailMessage(error);
      _busy = false;
      notifyListeners();
      return false;
    } on Object catch (_) {
      _error =
          'The account could not be created. Check the connection and try again.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  /// Signs in with the email and password, and reads the stored profile back.
  @override
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await _readUserDocument(user);
      }
      _busy = false;
      notifyListeners();
      return true;
    } on fb.FirebaseAuthException catch (error) {
      _error = _emailMessage(error);
      _busy = false;
      notifyListeners();
      return false;
    } on Object catch (_) {
      _error = 'Sign in did not complete. Check the connection and try again.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  /// Sends Firebase's password reset mail to [email].
  ///
  /// Returns null when the mail is on its way, or the sentence the screen
  /// shows. A wrong or unknown address comes back as a message rather than as
  /// silence, so the button never looks like it did nothing.
  @override
  Future<String?> sendPasswordReset(String email) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      _busy = false;
      notifyListeners();
      return null;
    } on fb.FirebaseAuthException catch (error) {
      _busy = false;
      notifyListeners();
      return _resetMessage(error);
    } on Object catch (_) {
      _busy = false;
      notifyListeners();
      return 'The reset mail did not go out. Check the connection and try again.';
    }
  }

  /// The errors a reset mail can produce, in words a person reads.
  static String _resetMessage(fb.FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-not-found':
        return 'No account uses that email address.';
      case 'too-many-requests':
        return 'Too many attempts just now. Wait a minute and try again.';
      case 'network-request-failed':
        return 'No connection. Try again once the device is online.';
      default:
        return 'The reset mail did not go out (${error.code}).';
    }
  }

  /// The profile document, written once when the account is created.
  Future<void> _writeUserDocument(
    fb.User user, {
    required String name,
    String? phone,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(<String, dynamic>{
            'name': name,
            'email': user.email,
            'phone': phone?.trim() ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'provider': 'password',
          }, SetOptions(merge: true));
    } on Object catch (_) {
      // A missing document must not block the sign up: the account exists in
      // Firebase Auth either way, and the name is on the auth record.
    }
  }

  /// Reads the profile document back, and takes its name when the auth record
  /// has none of its own.
  Future<void> _readUserDocument(fb.User user) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = snapshot.data();
      final stored = data == null ? null : data['name'] as String?;
      final missing = user.displayName == null || user.displayName!.isEmpty;
      if (missing && stored != null && stored.isNotEmpty) {
        await user.updateDisplayName(stored);
      }
    } on Object catch (_) {
      // Offline or rules refused the read; the auth record still signs in.
    }
  }

  /// The errors an email sign in or sign up can produce, in words a person reads.
  static String _emailMessage(fb.FirebaseAuthException error) =>
      emailMessageFor(error.code);

  /// The same sentences, by code, so a test can pin every one of them.
  static String emailMessageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account uses that email address.';
      case 'wrong-password':
        return 'That password is not right for this account.';
      // With email enumeration protection on, Firebase answers an unknown
      // address and a wrong password with the same code on purpose: the app is
      // not told which it was. So the sentence may not claim it was the
      // password - a person who typed an address with no account used to be
      // told their password was wrong.
      case 'invalid-credential':
        return 'That email and password do not match an account.';
      case 'email-already-in-use':
        return 'An account already uses that email address. Sign in instead.';
      case 'weak-password':
        return 'Choose a longer password, at least six characters.';
      case 'network-request-failed':
        return 'No connection. Try again once the device is online.';
      case 'operation-not-allowed':
        return 'Email sign in is not enabled for this project yet.';
      default:
        return 'That did not work ($code).';
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  static String _message(fb.FirebaseAuthException error) {
    switch (error.code) {
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'The GitHub window closed before the sign-in finished.';
      case 'popup-blocked':
        return 'The browser blocked the GitHub window. Allow pop-ups for this '
            'site, or sign in with email.';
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
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
