import 'dart:async';

import '../core/safe_change_notifier.dart';
import '../services/connectivity_service.dart';

/// Keeps track of whether the phone is online (used by the offline banner).
class ConnectivityViewModel extends SafeChangeNotifier {
  ConnectivityViewModel(this._service) {
    _loadInitialState();
    _subscription = _service.onlineChanges.listen((online) {
      _online = online;
      notifyListeners();
    });
  }

  final ConnectivityService _service;
  late final StreamSubscription<bool> _subscription;

  bool _online = true;

  bool get online => _online;

  Future<void> _loadInitialState() async {
    try {
      _online = await _service.isOnline();
      notifyListeners();
    } catch (_) {
      // If the check fails we assume online. Firestore handles the rest.
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
