// PLACEHOLDER FILE.
//
// Run `flutterfire configure` in the project folder. It replaces this file
// with the real settings for YOUR Firebase project. Until then the app shows
// a "Firebase setup required" screen instead of crashing.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'StudyBuddy is built for Android. Run flutterfire configure.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC8ezSR8KznWdvb0iSiSSc_7CegAPTIEw4',
    appId: '1:701496650679:android:813696a7ceca85120e1632',
    messagingSenderId: '701496650679',
    projectId: 'studybuddy-781f6',
    storageBucket: 'studybuddy-781f6.firebasestorage.app',
  );
}
