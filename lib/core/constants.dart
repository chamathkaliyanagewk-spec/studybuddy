/// Values used in more than one place.
class AppConstants {
  static const appName = 'StudyBuddy';

  static const maxTitleLength = 50;
  static const maxDescriptionLength = 120;
  static const maxCardTextLength = 300;
  static const minPasswordLength = 6;

  /// Firestore completes a write Future only after the SERVER confirms it.
  /// When the phone is offline that never happens, so we stop waiting after
  /// this time. The write is already saved in the local cache and is sent
  /// automatically when the connection returns.
  static const writeAckTimeout = Duration(seconds: 2);
}
