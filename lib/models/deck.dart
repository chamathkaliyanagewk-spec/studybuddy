import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_utils.dart';

/// A deck is a named group of flashcards (for example "Biology - Cells").
class Deck {
  const Deck({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.updatedAt,
    this.pendingSync = false,
  });

  final String id;
  final String title;
  final String description;
  final DateTime createdAt;

  /// Set by the Firestore server. `null` while the write is still pending.
  final DateTime? updatedAt;

  /// `true` when this deck was changed on this device and the change has not
  /// been confirmed by the server yet (used to show the "syncing" icon).
  final bool pendingSync;

  factory Deck.fromMap(
    String id,
    Map<String, dynamic> map, {
    bool pendingSync = false,
  }) {
    return Deck(
      id: id,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      createdAt: dateFromFirestore(map['createdAt']) ?? DateTime.now(),
      updatedAt: dateFromFirestore(map['updatedAt']),
      pendingSync: pendingSync,
    );
  }

  /// Fields stored in Firestore when a deck is created.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
