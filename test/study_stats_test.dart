import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/models/deck.dart';
import 'package:studybuddy/models/flash_card.dart';
import 'package:studybuddy/models/study_stats.dart';

Deck _deck(String id) => Deck(
      id: id,
      title: 'Deck $id',
      description: '',
      createdAt: DateTime(2026, 12, 1),
    );

FlashCard _card(String id, String deckId, CardStatus status) => FlashCard(
      id: id,
      deckId: deckId,
      question: 'Q$id',
      answer: 'A$id',
      createdAt: DateTime(2026, 12, 1),
      status: status,
    );

void main() {
  test('counts cards by status and ignores cards of deleted decks', () {
    final stats = StudyStats.from(
      [_deck('a'), _deck('b')],
      [
        _card('1', 'a', CardStatus.known),
        _card('2', 'a', CardStatus.known),
        _card('3', 'a', CardStatus.learning),
        _card('4', 'a', CardStatus.newCard),
        _card('5', 'b', CardStatus.known),
        _card('6', 'deleted', CardStatus.known),
      ],
    );

    expect(stats.totalDecks, 2);
    expect(stats.totalCards, 5);
    expect(stats.knownCards, 3);
    expect(stats.learningCards, 1);
    expect(stats.newCards, 1);
    expect(stats.masteryPercent, 60);
    expect(stats.deckProgress.first.fraction, 0.5);
  });

  test('mastery is zero when there are no cards', () {
    final stats = StudyStats.from([_deck('a')], []);
    expect(stats.masteryFraction, 0);
    expect(stats.masteryPercent, 0);
  });
}
