import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

/// The Firebase project this build talks to: OTLOB App (otlob-app-eg), Spark
/// plan. Two apps are registered in it, one web and one Android, and the values
/// below are the ones the console issues for each. They are public by design:
/// the security rules are what protect the data.
///
/// Passing these explicitly is what makes the app work on both platforms
/// without a `google-services.json` in the tree. Anyone who prefers the gradle
/// plugin can download that file from the console and add it to `android/app/`;
/// these options take precedence when they are filled in.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'OTLOB has no Firebase options for $defaultTargetPlatform yet. '
      'Register that platform in the Firebase console, or run flutterfire configure.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD9b-dIZa41us1yOrHsvm5hdx1Cn3nFtqI',
    appId: '1:52805592489:web:57b1afd100c0c8971250b8',
    messagingSenderId: '52805592489',
    projectId: 'otlob-app-eg',
    authDomain: 'otlob-app-eg.firebaseapp.com',
    storageBucket: 'otlob-app-eg.firebasestorage.app',
  );

  /// The Android app registered in the same project, package name
  /// `com.mostafaghonime.otlob_app`.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAXhcUzvPVwz8jo0Opwyps0XizoFt9CRHc',
    appId: '1:52805592489:android:a9bb2e98372b73261250b8',
    messagingSenderId: '52805592489',
    projectId: 'otlob-app-eg',
    storageBucket: 'otlob-app-eg.firebasestorage.app',
  );
}
