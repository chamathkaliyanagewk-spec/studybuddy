import 'package:flutter/foundation.dart';

/// A [ChangeNotifier] that ignores notifications after it was disposed.
///
/// Network calls and streams can finish after a screen was closed.
/// Calling notifyListeners() at that moment would throw an error.
class SafeChangeNotifier extends ChangeNotifier {
  bool _disposed = false;

  bool get isDisposed => _disposed;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
