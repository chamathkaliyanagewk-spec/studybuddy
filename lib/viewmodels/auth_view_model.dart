import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../core/error_messages.dart';
import '../core/safe_change_notifier.dart';
import '../services/auth_service.dart';

/// State and actions for login, registration and logout.
class AuthViewModel extends SafeChangeNotifier {
  AuthViewModel(AuthService service)
      : _service = service,
        _user = service.currentUser {
    _subscription = _service.userChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  final AuthService _service;
  late final StreamSubscription<User?> _subscription;

  User? _user;
  bool _busy = false;
  String? _error;

  User? get user => _user;
  bool get busy => _busy;
  String? get error => _error;

  /// Name to show in the app. Falls back to the part of the email before "@".
  String get displayName {
    final name = _user?.displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final email = _user?.email ?? '';
    return email.contains('@') ? email.split('@').first : 'Student';
  }

  String get email => _user?.email ?? '';

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) {
    return _run(() => _service.signIn(email: email.trim(), password: password));
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final ok = await _run(
      () => _service.register(
        name: name.trim(),
        email: email.trim(),
        password: password,
      ),
    );
    // updateDisplayName does not always trigger the stream, so read it again.
    _user = _service.currentUser;
    notifyListeners();
    return ok;
  }

  Future<bool> sendPasswordReset(String email) {
    return _run(() => _service.sendPasswordReset(email.trim()));
  }

  Future<void> signOut() => _service.signOut();

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      _error = friendlyFirebaseError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
