import 'package:connectivity_plus/connectivity_plus.dart';

/// Tells the app whether the phone has a network connection.
///
/// connectivity_plus reports whether Wi-Fi or mobile data is switched on, not
/// whether the internet really works. It is used only to show the offline
/// banner. Firestore decides for itself when it can sync.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<bool> isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return _hasConnection(results);
  }

  Stream<bool> get onlineChanges =>
      _connectivity.onConnectivityChanged.map(_hasConnection);

  static bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
