import 'package:firebase_auth/firebase_auth.dart';

import '../core/error_messages.dart';
import '../core/safe_change_notifier.dart';
import '../services/auth_service.dart';

/// Signs the student in as a guest when the app starts.
class AuthViewModel extends SafeChangeNotifier {
  AuthViewModel(AuthService service)
      : _service = service,
        _user = service.currentUser {
    // A guest from an earlier visit is already signed in. Otherwise sign in now.
    if (_user == null) retry();
  }

  final AuthService _service;

  User? _user;
  bool _busy = false;
  String? _error;

  User? get user => _user;

  /// True while the app is signing in.
  bool get busy => _busy;

  /// Message to show when signing in failed (for example no internet).
  String? get error => _error;

  Future<void> retry() async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _service.signInAnonymously();
    } catch (e) {
      _error = friendlyFirebaseError(e);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}