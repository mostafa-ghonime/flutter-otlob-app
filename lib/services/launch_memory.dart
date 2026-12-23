import 'package:shared_preferences/shared_preferences.dart';

/// What the app remembers between launches.
///
/// The arrival is the mark's own motion and it is four seconds long. On the
/// first launch that is a signature; on the second it is four seconds of the
/// app not being open yet. So the app remembers that it has played the full
/// arrival and plays the short cut after that.
abstract final class LaunchMemory {
  static const String _arrivalKey = 'mg.arrival.seen';
  static const String _onboardingKey = 'mg.onboarding.seen';

  /// True when the full arrival has already played on this device.
  ///
  /// Storage that cannot be read counts as seen: the short arrival is the safe
  /// default, because the one failure a person feels on every launch is the
  /// wait, not a missing flourish.
  static Future<bool> arrivalSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_arrivalKey) ?? false;
    } on Object {
      return true;
    }
  }

  static Future<void> markArrivalSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_arrivalKey, true);
    } on Object {
      // Nothing to remember it with. The next launch gets the short arrival,
      // which is the direction that costs the user nothing.
    }
  }

  /// True when the three opening slides have been shown on this device.
  ///
  /// They are an introduction, not a gate: after the first launch the app goes
  /// from the splash to the door, or to home when there is a session.
  static Future<bool> onboardingSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_onboardingKey) ?? false;
    } on Object {
      return true;
    }
  }

  static Future<void> markOnboardingSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingKey, true);
    } on Object {
      // Nothing to remember it with; the introduction plays once more.
    }
  }
}
