import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/deck.dart';
import '../models/flash_card.dart';

/// All reads and writes to Cloud Firestore for ONE signed-in user.
///
/// Data layout:
///   users/{uid}/decks/{deckId}
///   users/{uid}/cards/{cardId}      (each card stores its deckId)
///
/// OFFLINE BEHAVIOUR
/// - Streams (watchDecks / watchCards) are served from the local cache when
///   there is no internet, and updated again when the server answers.
/// - Writes are applied to the local cache immediately and queued. Firestore
///   sends them automatically when the connection returns.
/// - We use update() with only the changed fields, so two devices editing
///   different fields of the same card do not overwrite each other.
///   If both edit the SAME field, the last write to reach the server wins.
class FirestoreService {
  FirestoreService({required this.uid, FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _decks =>
      _db.collection('users').doc(uid).collection('decks');

  CollectionReference<Map<String, dynamic>> get _cards =>
      _db.collection('users').doc(uid).collection('cards');

  // ---------------------------------------------------------------- reads

  /// Newest decks first. includeMetadataChanges lets us see hasPendingWrites,
  /// so the UI can show which items are not synced yet.
  Stream<List<Deck>> watchDecks() {
    return _decks
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Deck.fromMap(
                  doc.id,
                  doc.data(),
                  pendingSync: doc.metadata.hasPendingWrites,
                ),
              )
              .toList(),
        );
  }

  /// Oldest cards first (the order the student created them).
  Stream<List<FlashCard>> watchCards() {
    return _cards
        .orderBy('createdAt')
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => FlashCard.fromMap(
                  doc.id,
                  doc.data(),
                  pendingSync: doc.metadata.hasPendingWrites,
                ),
              )
              .toList(),
        );
  }

  // ---------------------------------------------------------------- decks

  Future<void> createDeck({
    required String title,
    required String description,
  }) {
    final ref = _decks.doc();
    final deck = Deck(
      id: ref.id,
      title: title.trim(),
      description: description.trim(),
      createdAt: DateTime.now(),
    );
    return _commit(
      ref.set({...deck.toMap(), 'updatedAt': FieldValue.serverTimestamp()}),
    );
  }

  Future<void> updateDeck(
    String deckId, {
    required String title,
    required String description,
  }) {
    return _commit(
      _decks.doc(deckId).update({
        'title': title.trim(),
        'description': description.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  /// Deletes a deck and every card inside it in one atomic batch.
  Future<void> deleteDeck(String deckId) async {
    final cards = await _cardsOfDeck(deckId);
    final batch = _db.batch();
    for (final doc in cards.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_decks.doc(deckId));
    await _commit(batch.commit());
  }

  // ---------------------------------------------------------------- cards

  Future<void> createCard({
    required String deckId,
    required String question,
    required String answer,
  }) {
    final ref = _cards.doc();
    final card = FlashCard(
      id: ref.id,
      deckId: deckId,
      question: question.trim(),
      answer: answer.trim(),
      createdAt: DateTime.now(),
    );
    return _commit(
      ref.set({...card.toMap(), 'updatedAt': FieldValue.serverTimestamp()}),
    );
  }

  Future<void> updateCard(
    String cardId, {
    required String question,
    required String answer,
  }) {
    return _commit(
      _cards.doc(cardId).update({
        'question': question.trim(),
        'answer': answer.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  Future<void> setCardStatus(String cardId, CardStatus status) {
    return _commit(
      _cards.doc(cardId).update({
        'status': status.name,
        'lastReviewedAt': Timestamp.now(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  Future<void> deleteCard(String cardId) {
    return _commit(_cards.doc(cardId).delete());
  }

  /// Sets every card of the deck back to "New".
  Future<void> resetDeckProgress(String deckId) async {
    final cards = await _cardsOfDeck(deckId);
    final batch = _db.batch();
    for (final doc in cards.docs) {
      batch.update(doc.reference, {
        'status': CardStatus.newCard.name,
        'lastReviewedAt': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await _commit(batch.commit());
  }

  // -------------------------------------------------------------- helpers

  /// Reads the cards of a deck from the LOCAL cache only.
  ///
  /// The app already listens to the whole cards collection (watchCards), so
  /// the cache is always up to date. Reading from the cache also avoids the
  /// long wait Firestore has before it decides the phone is offline.
  Future<QuerySnapshot<Map<String, dynamic>>> _cardsOfDeck(String deckId) {
    return _cards
        .where('deckId', isEqualTo: deckId)
        .get(const GetOptions(source: Source.cache));
  }

  /// Waits for a write, but not forever.
  ///
  /// A Firestore write Future completes only when the SERVER confirms it.
  /// Offline that can take hours, which would freeze the screen. The write is
  /// already stored locally, so after a short wait we let the UI continue.
  /// Real errors (for example permission-denied) still reach the caller.
  Future<void> _commit(Future<void> write) async {
    try {
      await write.timeout(AppConstants.writeAckTimeout);
    } on TimeoutException {
      // Saved locally. Will be synced when the connection returns.
    }
  }
}
