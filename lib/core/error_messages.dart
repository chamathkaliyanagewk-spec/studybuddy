import 'package:firebase_auth/firebase_auth.dart';

/// Turns a Firebase error into a short message a student can understand.
String friendlyFirebaseError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'operation-not-allowed':
        return 'Guest sign-in is turned off. In the Firebase console open '
            'Authentication > Sign-in method and enable Anonymous.';
      case 'network-request-failed':
        return 'No internet connection. The app needs the internet the first '
            'time it starts.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return error.message ?? 'Could not start the app. Please try again.';
    }
  }

  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'You do not have permission to do that. Please restart the app.';
      case 'not-found':
        return 'That item no longer exists. It may have been deleted on another device.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'The server cannot be reached. Your changes stay on this device and will sync later.';
      default:
        return error.message ?? 'Something went wrong. Please try again.';
    }
  }

  return 'Something went wrong. Please try again.';
}