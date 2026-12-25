import 'package:shared_preferences/shared_preferences.dart';

/// The shop's session, kept on the device.
///
/// The shop's token was held in memory only, so a reload or a process kill lost
/// it: Orders, Addresses and order-by-number then read the app's old store and
/// reported an account with no orders and no address, which is a wrong answer
/// rather than an empty one. The token is the shop's own, it is not a password,
/// and it is what the app needs to ask the shop the questions it already asked.
///
/// It is read once at launch, before the first frame, so no screen asks the
/// shop before the session is back.
abstract final class ShopSessionStore {
  static const String _tokenKey = 'mg.shop.token';
  static const String _emailKey = 'mg.shop.email';
  static const String _nameKey = 'mg.shop.name';

  /// The session as it was last written, read at launch.
  static ({String token, String email, String name})? cached;

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey) ?? '';
      if (token.isEmpty) {
        cached = null;
        return;
      }
      cached = (
        token: token,
        email: prefs.getString(_emailKey) ?? '',
        name: prefs.getString(_nameKey) ?? '',
      );
    } on Object {
      // Storage that cannot be read costs a sign-in, not the screen.
      cached = null;
    }
  }

  static Future<void> write({
    required String token,
    required String email,
    required String name,
  }) async {
    cached = (token: token, email: email, name: name);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_emailKey, email);
      await prefs.setString(_nameKey, name);
    } on Object {
      // The session still works for this run; the next sign-in writes again.
    }
  }

  static Future<void> clear() async {
    cached = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_emailKey);
      await prefs.remove(_nameKey);
    } on Object {
      // Nothing to do: the in-memory session is already gone.
    }
  }
}
