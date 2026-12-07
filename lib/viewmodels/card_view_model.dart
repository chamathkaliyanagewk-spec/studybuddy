import 'dart:async';

import '../core/error_messages.dart';
import '../core/safe_change_notifier.dart';
import '../models/flash_card.dart';
import '../services/firestore_service.dart';

/// Holds all flashcards of the user and the actions on them.
///
/// One listener for ALL cards keeps the code simple: the deck screen filters
/// by deck, and the dashboard needs every card anyway.
class CardViewModel extends SafeChangeNotifier {
  CardViewModel(this._service) {
    _subscription = _service.watchCards().listen(
      (cards) {
        _all = cards;
        _loading = false;
        notifyListeners();
      },
      onError: (Object error) {
        _loading = false;
        _error = friendlyFirebaseError(error);
        notifyListeners();
      },
    );
  }

  final FirestoreService _service;
  late final StreamSubscription<List<FlashCard>> _subscription;

  List<FlashCard> _all = const [];
  bool _loading = true;
  String? _error;

  bool get loading => _loading;

  String? get error => _error;

  List<FlashCard> get allCards => _all;

  int get pendingCount => _all.where((c) => c.pendingSync).length;

  bool get hasPendingWrites => pendingCount > 0;

  /// Cards of one deck, optionally filtered by a search text.
  List<FlashCard> cardsForDeck(String deckId, {String query = ''}) {
    final q = query.trim().toLowerCase();
    return _all.where((card) {
      if (card.deckId != deckId) return false;
      if (q.isEmpty) return true;
      return card.question.toLowerCase().contains(q) ||
          card.answer.toLowerCase().contains(q);
    }).toList();
  }

  int countFor(String deckId) => _all.where((c) => c.deckId == deckId).length;

  int knownFor(String deckId) => _all
      .where((c) => c.deckId == deckId && c.status == CardStatus.known)
      .length;

  Future<bool> createCard({
    required String deckId,
    required String question,
    required String answer,
  }) {
    return _run(
      () => _service.createCard(
        deckId: deckId,
        question: question,
        answer: answer,
      ),
    );
  }

  Future<bool> updateCard(
    String id, {
    required String question,
    required String answer,
  }) {
    return _run(
      () => _service.updateCard(id, question: question, answer: answer),
    );
  }

  Future<bool> setStatus(String id, CardStatus status) {
    return _run(() => _service.setCardStatus(id, status));
  }

  Future<bool> deleteCard(String id) => _run(() => _service.deleteCard(id));

  Future<bool> resetDeckProgress(String deckId) {
    return _run(() => _service.resetDeckProgress(deckId));
  }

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
