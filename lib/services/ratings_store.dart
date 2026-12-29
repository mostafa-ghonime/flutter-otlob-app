import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A person's own star rating of a dish, kept on the device.
///
/// The shop serves no ratings: no average, no count, no way to post one. So
/// these are the reader's own note to self - "I liked this" - and they live
/// where a note lives, on the phone, under the account that made them. Nothing
/// here is sent anywhere, and nothing here can be mistaken for a shop figure,
/// because nothing else reads it.
///
/// One key per account, so the same phone signed into a different account
/// shows that account's ratings and not the previous person's.
abstract final class RatingsStore {
  /// The storage key for one account. The owner string is built by the app from
  /// the shop session, the app session, or nothing at all.
  static String keyFor(String owner) => 'mg.ratings.$owner';

  static Future<Map<String, int>> read(String owner) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(keyFor(owner));
      if (raw == null || raw.isEmpty) {
        return <String, int>{};
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return <String, int>{};
      }
      return <String, int>{
        for (final entry in decoded.entries)
          if (entry.value is int) '${entry.key}': entry.value as int,
      };
    } on Object {
      // Storage that cannot be read is not a reason to lose the screen: the
      // stars start empty and the next tap writes again.
      return <String, int>{};
    }
  }

  static Future<void> write(String owner, Map<String, int> ratings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(keyFor(owner), jsonEncode(ratings));
    } on Object {
      // The star still fills for this session; the next tap tries again.
    }
  }
}
