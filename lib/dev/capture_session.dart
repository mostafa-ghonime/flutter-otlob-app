import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/services/auth_gateway.dart';

/// A session that exists only for a recording build.
///
/// The clips of the screens behind the sign-in gate are taken from the running
/// web build, and the gate is real: without a session every URL lands on the
/// login screen. This holds a signed-in account in memory so the documentation
/// build can walk the app, exactly as `STATE_HARNESS` does for the screenshots.
///
/// It is dead in every build made without `--dart-define=CAPTURE_SESSION=true`,
/// and it never touches the real project: it stores nothing and signs nobody
/// in anywhere.
class CaptureAuth extends AuthGateway {
  CaptureAuth({required AppUser user}) : _user = user;

  AppUser? _user;
  String? _error;
  bool _busy = false;

  @override
  AppUser? get user => _user;

  @override
  bool get isSignedIn => _user != null;

  @override
  bool get busy => _busy;

  @override
  String? get error => _error;

  @override
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async => isSignedIn;

  @override
  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async => isSignedIn;

  @override
  Future<bool> signInWithGitHub() async => isSignedIn;

  @override
  Future<String?> sendPasswordReset(String email) async => null;

  @override
  Future<bool> updateDisplayName(String name) async {
    final current = _user;
    if (current == null) {
      return false;
    }
    _user = AppUser(
      uid: current.uid,
      displayName: name,
      email: current.email,
      photoUrl: current.photoUrl,
      provider: current.provider,
    );
    notifyListeners();
    return true;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }
}
