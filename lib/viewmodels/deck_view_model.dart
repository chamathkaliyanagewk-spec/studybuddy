import 'dart:async';

import '../core/error_messages.dart';
import '../core/safe_change_notifier.dart';
import '../models/deck.dart';
import '../services/firestore_service.dart';

/// Holds the user's decks and the actions on them (create, edit, delete, search).
class DeckViewModel extends SafeChangeNotifier {
  DeckViewModel(this._service) {
    _subscription = _service.watchDecks().listen(
      (decks) {
        _all = decks;
        _loading = false;
        _loadError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _loading = false;
        _loadError = friendlyFirebaseError(error);
        notifyListeners();
      },
    );
  }

  final FirestoreService _service;
  late final StreamSubscription<List<Deck>> _subscription;

  List<Deck> _all = const [];
  bool _loading = true;
  String? _loadError;
  String? _error;
  String _query = '';

  bool get loading => _loading;

  /// Problem while loading the list from Firestore.
  String? get loadError => _loadError;

  /// Problem with the last create, edit or delete action.
  String? get error => _error;

  List<Deck> get allDecks => _all;

  /// Decks that match the search text (title or description).
  List<Deck> get decks {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all
        .where(
          (d) =>
              d.title.toLowerCase().contains(q) ||
              d.description.toLowerCase().contains(q),
        )
        .toList();
  }

  int get pendingCount => _all.where((d) => d.pendingSync).length;

  bool get hasPendingWrites => pendingCount > 0;

  Deck? byId(String id) {
    for (final deck in _all) {
      if (deck.id == id) return deck;
    }
    return null;
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  Future<bool> createDeck({required String title, required String description}) {
    return _run(
      () => _service.createDeck(title: title, description: description),
    );
  }

  Future<bool> updateDeck(
    String id, {
    required String title,
    required String description,
  }) {
    return _run(
      () => _service.updateDeck(id, title: title, description: description),
    );
  }

  Future<bool> deleteDeck(String id) => _run(() => _service.deleteDeck(id));

  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      _error = null;
      return true;
    } catch (e) {
      _error = friendlyFirebaseError(e);
      return false;
    } finally {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
