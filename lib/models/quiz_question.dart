import 'flash_card.dart';

/// One multiple-choice question built from a flashcard.
class QuizQuestion {
  const QuizQuestion({
    required this.card,
    required this.options,
    required this.correctIndex,
  });

  final FlashCard card;
  final List<String> options;
  final int correctIndex;

  String get question => card.question;

  String get correctAnswer => options[correctIndex];
}