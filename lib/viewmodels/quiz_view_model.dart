import 'dart:math';

import '../core/safe_change_notifier.dart';
import '../models/flash_card.dart';
import '../models/quiz_question.dart';

/// Runs one multiple-choice quiz made from the cards of a deck.
class QuizViewModel extends SafeChangeNotifier {
  QuizViewModel({
    required List<FlashCard> cards,
    Random? random,
    this.maxOptions = 4,
  })  : _cards = List<FlashCard>.of(cards),
        _random = random ?? Random() {
    _questions = buildQuestions(_cards, _random, maxOptions);
  }

  final int maxOptions;
  final List<FlashCard> _cards;
  final Random _random;
  late List<QuizQuestion> _questions;

  int _index = 0;
  int? _selected;
  int _score = 0;

  /// Builds one question per card. A card is skipped when no other card has a
  /// different answer to use as a wrong option.
  static List<QuizQuestion> buildQuestions(
    List<FlashCard> cards,
    Random random,
    int maxOptions,
  ) {
    String key(String text) => text.trim().toLowerCase();

    final shuffled = List<FlashCard>.of(cards)..shuffle(random);
    final questions = <QuizQuestion>[];

    for (final card in shuffled) {
      final correct = card.answer.trim();
      final seen = <String>{key(correct)};
      final wrong = <String>[];
      for (final other in cards) {
        // add() returns false when the answer was already used.
        if (seen.add(key(other.answer))) wrong.add(other.answer.trim());
      }
      if (wrong.isEmpty) continue;

      wrong.shuffle(random);
      final options = <String>[...wrong.take(maxOptions - 1), correct]
        ..shuffle(random);
      questions.add(
        QuizQuestion(
          card: card,
          options: options,
          correctIndex: options.indexOf(correct),
        ),
      );
    }
    return questions;
  }

  int get total => _questions.length;

  bool get isEmpty => _questions.isEmpty;

  bool get finished => _index >= _questions.length;

  QuizQuestion? get current => finished ? null : _questions[_index];

  /// Number of the question on screen, starting at 1.
  int get position => finished ? total : _index + 1;

  bool get isLastQuestion => _index == total - 1;

  int? get selectedIndex => _selected;

  bool get answered => _selected != null;

  int get score => _score;

  int get percent => total == 0 ? 0 : (score * 100 / total).round();

  double get progress => total == 0 ? 0 : _index / total;

  /// The student taps an option. Only the first tap counts.
  void select(int optionIndex) {
    final question = current;
    if (question == null || answered) return;
    _selected = optionIndex;
    if (optionIndex == question.correctIndex) _score++;
    notifyListeners();
  }

  /// Moves to the next question (only after the current one was answered).
  void next() {
    if (!answered) return;
    _index++;
    _selected = null;
    notifyListeners();
  }

  /// Starts again with new questions and a new random order.
  void restart() {
    _questions = buildQuestions(_cards, _random, maxOptions);
    _index = 0;
    _selected = null;
    _score = 0;
    notifyListeners();
  }
}