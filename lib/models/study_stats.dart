import 'deck.dart';
import 'flash_card.dart';

/// Progress of one deck (used by the dashboard).
class DeckProgress {
  const DeckProgress({
    required this.deck,
    required this.total,
    required this.known,
  });

  final Deck deck;
  final int total;
  final int known;

  double get fraction => total == 0 ? 0 : known / total;
}

/// Numbers shown on the progress dashboard.
class StudyStats {
  const StudyStats({
    required this.totalDecks,
    required this.totalCards,
    required this.knownCards,
    required this.learningCards,
    required this.newCards,
    required this.deckProgress,
  });

  final int totalDecks;
  final int totalCards;
  final int knownCards;
  final int learningCards;
  final int newCards;
  final List<DeckProgress> deckProgress;

  /// Builds the statistics from the user's decks and cards.
  /// Cards that belong to a deck that no longer exists are ignored.
  factory StudyStats.from(List<Deck> decks, List<FlashCard> cards) {
    final deckIds = decks.map((d) => d.id).toSet();
    final valid = cards.where((c) => deckIds.contains(c.deckId)).toList();

    int countStatus(CardStatus status) =>
        valid.where((c) => c.status == status).length;

    final progress = decks.map((deck) {
      final inDeck = valid.where((c) => c.deckId == deck.id).toList();
      return DeckProgress(
        deck: deck,
        total: inDeck.length,
        known: inDeck.where((c) => c.status == CardStatus.known).length,
      );
    }).toList();

    return StudyStats(
      totalDecks: decks.length,
      totalCards: valid.length,
      knownCards: countStatus(CardStatus.known),
      learningCards: countStatus(CardStatus.learning),
      newCards: countStatus(CardStatus.newCard),
      deckProgress: progress,
    );
  }

  double get masteryFraction => totalCards == 0 ? 0 : knownCards / totalCards;

  int get masteryPercent => (masteryFraction * 100).round();
}
