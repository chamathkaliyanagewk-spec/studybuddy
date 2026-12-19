import 'package:firebase_auth/firebase_auth.dart';

/// Talks to Firebase Authentication.
///
/// StudyBuddy has no login screen. The app signs in as an anonymous guest.
/// Firebase remembers that guest on the phone, so the same decks and cards
/// come back every time the app is opened (even offline).
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;

  /// Returns the existing guest, or creates one (this needs the internet
  /// the very first time only).
  Future<User> signInAnonymously() async {
    final existing = _auth.currentUser;
    if (existing != null) return existing;
    final credential = await _auth.signInAnonymously();
    return credential.user!;
  }
}