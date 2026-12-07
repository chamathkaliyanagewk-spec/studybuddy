import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_utils.dart';

/// How well the student knows a card.
enum CardStatus {
  newCard('New'),
  learning('Learning'),
  known('Known');

  const CardStatus(this.label);

  final String label;

  /// Converts the text stored in Firestore back to a status.
  /// Unknown or missing values become [CardStatus.newCard].
  static CardStatus fromName(String? name) {
    for (final status in CardStatus.values) {
      if (status.name == name) return status;
    }
    return CardStatus.newCard;
  }
}

/// One flashcard: a question on the front and an answer on the back.
class FlashCard {
  const FlashCard({
    required this.id,
    required this.deckId,
    required this.question,
    required this.answer,
    required this.createdAt,
    this.status = CardStatus.newCard,
    this.lastReviewedAt,
    this.pendingSync = false,
  });

  final String id;
  final String deckId;
  final String question;
  final String answer;
  final DateTime createdAt;
  final CardStatus status;
  final DateTime? lastReviewedAt;
  final bool pendingSync;

  factory FlashCard.fromMap(
    String id,
    Map<String, dynamic> map, {
    bool pendingSync = false,
  }) {
    return FlashCard(
      id: id,
      deckId: (map['deckId'] as String?) ?? '',
      question: (map['question'] as String?) ?? '',
      answer: (map['answer'] as String?) ?? '',
      createdAt: dateFromFirestore(map['createdAt']) ?? DateTime.now(),
      status: CardStatus.fromName(map['status'] as String?),
      lastReviewedAt: dateFromFirestore(map['lastReviewedAt']),
      pendingSync: pendingSync,
    );
  }

  /// Fields stored in Firestore when a card is created.
  Map<String, dynamic> toMap() {
    return {
      'deckId': deckId,
      'question': question,
      'answer': answer,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      if (lastReviewedAt != null)
        'lastReviewedAt': Timestamp.fromDate(lastReviewedAt!),
    };
  }
}
