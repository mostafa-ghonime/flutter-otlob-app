import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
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
    _subscription = _auth.authStateChanges().listen((fb.User? user) {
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
  AppUser? get user => _map(_auth.currentUser);
  bool get isSignedIn => _auth.currentUser != null;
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
      notifyListeners();
      return true;
    } catch (_) {
      _error = 'The name could not be saved to the account.';
      notifyListeners();
      return false;
    }
  }


  /// Creates the account in Firebase, names it, and writes its user document.
  ///
  /// The document is what the profile screen reads back on the next sign in,
  /// so the name survives even when the provider carries none.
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
      final fb.UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fb.User? user = credential.user;
      if (user != null) {
        final String trimmed = name.trim();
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
    } catch (_) {
      _error = 'The account could not be created. Check the connection and try again.';
      _busy = false;
      notifyListeners();
      return false;
    }
  }

  /// Signs in with the email and password, and reads the stored profile back.
  Future<bool> signInWithEmail({required String email, required String password}) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final fb.UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fb.User? user = credential.user;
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
    } catch (_) {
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
    } catch (_) {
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
  Future<void> _writeUserDocument(fb.User user, {required String name, String? phone}) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(<String, dynamic>{
        'name': name,
        'email': user.email,
        'phone': phone?.trim() ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'provider': 'password',
      }, SetOptions(merge: true));
    } catch (_) {
      // A missing document must not block the sign up: the account exists in
      // Firebase Auth either way, and the name is on the auth record.
    }
  }

  /// Reads the profile document back, and takes its name when the auth record
  /// has none of its own.
  Future<void> _readUserDocument(fb.User user) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final Map<String, dynamic>? data = snapshot.data();
      final String? stored = data == null ? null : data['name'] as String?;
      final bool missing = user.displayName == null || user.displayName!.isEmpty;
      if (missing && stored != null && stored.isNotEmpty) {
        await user.updateDisplayName(stored);
      }
    } catch (_) {
      // Offline or rules refused the read; the auth record still signs in.
    }
  }

  /// The errors an email sign in or sign up can produce, in words a person reads.
  static String _emailMessage(fb.FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account uses that email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'That password is not right for this account.';
      case 'email-already-in-use':
        return 'An account already uses that email address. Sign in instead.';
      case 'weak-password':
        return 'Choose a longer password, at least six characters.';
      case 'network-request-failed':
        return 'No connection. Try again once the device is online.';
      case 'operation-not-allowed':
        return 'Email sign in is not enabled for this project yet.';
      default:
        return 'That did not work (${error.code}).';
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
