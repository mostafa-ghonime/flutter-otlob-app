import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The four moments that answer in the hand, and nothing else.
///
/// Android is the platform that feels these; the web build has no vibration
/// and every call here does nothing there. The README's build notes list the
/// same four moments so the owner knows what to expect when he runs it.
abstract final class Haptics {
  /// A primary button going down under the finger.
  static void press() => _fire(HapticFeedback.selectionClick);

  /// Something landed in the cart.
  static void added() => _fire(HapticFeedback.lightImpact);

  /// The order went through.
  static void placed() => _fire(HapticFeedback.mediumImpact);

  /// An action came back with a failure, such as a wrong password.
  static void failed() => _fire(HapticFeedback.heavyImpact);

  static void _fire(Future<void> Function() call) {
    if (kIsWeb) {
      return;
    }
    // A device without a vibrator must not turn a button press into an error.
    unawaited(call().catchError((Object _) {}));
  }
}
