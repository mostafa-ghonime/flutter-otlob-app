import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/services/auth_gateway.dart';

/// A session the test drives: it can succeed, fail with any sentence the real
/// service would produce, or take its time.
class FakeAuth extends AuthGateway {
  FakeAuth({
    AppUser? user,
    this.failWith,
    this.githubFailsWith,
    this.succeeds = true,
    this.delay = Duration.zero,
    this.displayName,
  }) : _user = user;

  /// The name the account carries once it signs in, so a screen that greets
  /// the account can be tested with a real name rather than an address.
  final String? displayName;

  AppUser? _user;
  String? failWith;
  String? githubFailsWith;
  bool succeeds;
  Duration delay;
  String? _error;
  bool _busy = false;

  /// Every call the screens made, so a test can assert what was attempted.
  final List<String> calls = <String>[];

  @override
  AppUser? get user => _user;

  @override
  bool get isSignedIn => _user != null;

  @override
  bool get busy => _busy;

  @override
  String? get error => _error;

  Future<void> _wait() async {
    _busy = true;
    notifyListeners();
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
  }

  void _settle({String? error}) {
    _error = error;
    _busy = false;
    notifyListeners();
  }

  @override
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    calls.add('email:$email');
    await _wait();
    if (!succeeds) {
      _settle(error: failWith ?? 'That did not work.');
      return false;
    }
    _user = AppUser(uid: 'uid-$email', email: email, displayName: displayName);
    _settle();
    return true;
  }

  @override
  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    calls.add('signup:$email');
    await _wait();
    if (!succeeds) {
      _settle(error: failWith ?? 'That did not work.');
      return false;
    }
    _user = AppUser(uid: 'uid-$email', email: email, displayName: name);
    _settle();
    return true;
  }

  @override
  Future<bool> signInWithGitHub() async {
    calls.add('github');
    await _wait();
    if (githubFailsWith != null) {
      _settle(error: githubFailsWith);
      return false;
    }
    _user = const AppUser(uid: 'gh-uid', email: 'reviewer@bite.app');
    _settle();
    return true;
  }

  @override
  Future<String?> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    await _wait();
    _settle();
    return null;
  }

  @override
  Future<bool> updateDisplayName(String name) async {
    calls.add('rename:$name');
    _settle();
    return true;
  }

  @override
  Future<void> signOut() async {
    calls.add('signout');
    _user = null;
    _settle();
  }
}
