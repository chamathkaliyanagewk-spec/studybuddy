import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/models/deck.dart';
import 'package:studybuddy/models/flash_card.dart';

void main() {
  group('Deck', () {
    test('fromMap reads fields and defaults the missing ones', () {
      final deck = Deck.fromMap('d1', {
        'title': 'Biology',
        'createdAt': DateTime(2026, 12, 1),
      });

      expect(deck.id, 'd1');
      expect(deck.title, 'Biology');
      expect(deck.description, '');
      expect(deck.createdAt, DateTime(2026, 12, 1));
      expect(deck.updatedAt, isNull);
      expect(deck.pendingSync, isFalse);
    });

    test('toMap stores the creation date as a Firestore timestamp', () {
      final map = Deck(
        id: 'd1',
        title: 'Biology',
        description: 'Cells',
        createdAt: DateTime(2026, 12, 1),
      ).toMap();

      expect(map['title'], 'Biology');
      expect(map['description'], 'Cells');
      expect(map['createdAt'], isA<Timestamp>());
    });
  });

  group('FlashCard', () {
    test('fromMap parses the status and pending flag', () {
      final card = FlashCard.fromMap(
        'c1',
        {
          'deckId': 'd1',
          'question': 'What is DNA?',
          'answer': 'Genetic material',
          'status': 'known',
          'createdAt': DateTime(2026, 12, 2),
        },
        pendingSync: true,
      );

      expect(card.deckId, 'd1');
      expect(card.status, CardStatus.known);
      expect(card.pendingSync, isTrue);
    });

    test('an unknown status falls back to newCard', () {
      expect(CardStatus.fromName('something-else'), CardStatus.newCard);
      expect(CardStatus.fromName(null), CardStatus.newCard);
    });

    test('toMap leaves out lastReviewedAt when the card was never reviewed', () {
      final map = FlashCard(
        id: 'c1',
        deckId: 'd1',
        question: 'Q',
        answer: 'A',
        createdAt: DateTime(2026, 12, 2),
      ).toMap();

      expect(map['status'], 'newCard');
      expect(map.containsKey('lastReviewedAt'), isFalse);
    });
  });
}
