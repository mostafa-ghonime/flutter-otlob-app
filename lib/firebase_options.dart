import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

/// The Firebase project this build talks to: OTLOB App (otlob-app-eg), Spark
/// plan. The web values are the ones the console issues for the registered web
/// app; they are public by design, and the security rules are what protect the
/// data.
///
/// Only the web app is registered today. To run the same code on Android, add
/// the Android app in the console and fill [android] in, or run
/// `flutterfire configure` and let it rewrite this file.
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

  /// Filled in when the Android app is registered in the same project.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '52805592489',
    projectId: 'otlob-app-eg',
    storageBucket: 'otlob-app-eg.firebasestorage.app',
  );
}
