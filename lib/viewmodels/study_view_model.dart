import 'dart:async';
import 'dart:math';

import '../core/safe_change_notifier.dart';
import '../models/flash_card.dart';

/// Runs one study session: shows the cards one by one in random order.
class StudyViewModel extends SafeChangeNotifier {
  StudyViewModel({
    required List<FlashCard> cards,
    required this.onStatusChange,
    Random? random,
  })  : _random = random,
        _queue = List<FlashCard>.of(cards)..shuffle(random);

  /// Studies the cards that are not "Known" yet.
  /// If every card is already known, the whole deck is studied again.
  factory StudyViewModel.forDeck({
    required List<FlashCard> cards,
    required Future<bool> Function(String cardId, CardStatus status)
        onStatusChange,
    Random? random,
  }) {
    final unknown = cards.where((c) => c.status != CardStatus.known).toList();
    return StudyViewModel(
      cards: unknown.isEmpty ? cards : unknown,
      onStatusChange: onStatusChange,
      random: random,
    );
  }

  /// Saves the new status of a card (the card view model does this).
  final Future<bool> Function(String cardId, CardStatus status) onStatusChange;

  final Random? _random;
  final List<FlashCard> _queue;

  int _index = 0;
  bool _showAnswer = false;
  int _knownCount = 0;
  int _againCount = 0;

  int get total => _queue.length;

  /// Number of the card on screen, starting at 1.
  int get position => finished ? total : _index + 1;

  bool get finished => _index >= _queue.length;

  FlashCard? get current => finished ? null : _queue[_index];

  bool get showAnswer => _showAnswer;

  int get knownCount => _knownCount;

  int get againCount => _againCount;

  /// 0.0 to 1.0, how much of the session is done.
  double get progress => total == 0 ? 0 : _index / total;

  void flip() {
    if (finished) return;
    _showAnswer = !_showAnswer;
    notifyListeners();
  }

  void markKnown() => _answer(CardStatus.known);

  void markAgain() => _answer(CardStatus.learning);

  void _answer(CardStatus status) {
    final card = current;
    if (card == null) return;

    // The card view model handles errors itself, so we do not wait for it.
    unawaited(onStatusChange(card.id, status));

    if (status == CardStatus.known) {
      _knownCount++;
    } else {
      _againCount++;
    }
    _index++;
    _showAnswer = false;
    notifyListeners();
  }

  /// Starts the same cards again in a new random order.
  void restart() {
    _queue.shuffle(_random);
    _index = 0;
    _showAnswer = false;
    _knownCount = 0;
    _againCount = 0;
    notifyListeners();
  }
}
