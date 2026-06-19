// Firebase configuration for StockBirch.
//
// The WEB options below were taken from the Firebase console (the config you
// provided). Android / iOS / macOS / Windows are NOT configured yet — run
// `flutterfire configure` (or `dart run flutterfire_cli:flutterfire configure`)
// to fill them in. Until then, [NotificationService] guards initialisation so
// the app still runs on those platforms (push just stays disabled there).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        throw UnsupportedError(
          'Firebase is not configured for this platform yet. '
          'Run `flutterfire configure` to generate the native options.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not available for this platform.',
        );
    }
  }

  // From android/app/google-services.json (package co.paygala.stockbirch).
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDiXIajqbmCDcSlAlnrcoW-yBTOQRkA4Dg',
    appId: '1:636814091455:android:d88ac4f23e83485d99120a',
    messagingSenderId: '636814091455',
    projectId: 'stockbirch-5aacc',
    storageBucket: 'stockbirch-5aacc.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAjtGczEJkqf-OL0uItqAWtjxgGS9C7d-I',
    appId: '1:636814091455:web:cbb3adbe99372f4a99120a',
    messagingSenderId: '636814091455',
    projectId: 'stockbirch-5aacc',
    authDomain: 'stockbirch-5aacc.firebaseapp.com',
    storageBucket: 'stockbirch-5aacc.firebasestorage.app',
    measurementId: 'G-HRV4VYG40T',
  );
}
