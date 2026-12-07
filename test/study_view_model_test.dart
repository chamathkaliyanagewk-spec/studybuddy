import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/models/flash_card.dart';
import 'package:studybuddy/viewmodels/study_view_model.dart';

FlashCard _card(String id, CardStatus status) => FlashCard(
      id: id,
      deckId: 'deck',
      question: 'Q$id',
      answer: 'A$id',
      createdAt: DateTime(2026, 12, 1),
      status: status,
    );

void main() {
  late List<(String, CardStatus)> saved;

  Future<bool> record(String id, CardStatus status) async {
    saved.add((id, status));
    return true;
  }

  setUp(() => saved = []);

  test('goes through every card and saves the status of each answer', () {
    final vm = StudyViewModel(
      cards: [
        _card('1', CardStatus.newCard),
        _card('2', CardStatus.newCard),
        _card('3', CardStatus.newCard),
      ],
      onStatusChange: record,
      random: Random(1),
    );

    expect(vm.total, 3);
    expect(vm.finished, isFalse);

    vm.markKnown();
    vm.markAgain();
    vm.markKnown();

    expect(vm.finished, isTrue);
    expect(vm.knownCount, 2);
    expect(vm.againCount, 1);
    expect(saved.length, 3);
    expect(
      saved.where((s) => s.$2 == CardStatus.known).length,
      2,
    );
  });

  test('flip toggles the visible side and a new card starts on the question', () {
    final vm = StudyViewModel(
      cards: [_card('1', CardStatus.newCard), _card('2', CardStatus.newCard)],
      onStatusChange: record,
      random: Random(1),
    );

    expect(vm.showAnswer, isFalse);
    vm.flip();
    expect(vm.showAnswer, isTrue);
    vm.markKnown();
    expect(vm.showAnswer, isFalse);
  });

  test('forDeck skips known cards, but studies all when everything is known', () {
    final mixed = StudyViewModel.forDeck(
      cards: [_card('1', CardStatus.known), _card('2', CardStatus.learning)],
      onStatusChange: record,
    );
    expect(mixed.total, 1);
    expect(mixed.current!.id, '2');

    final allKnown = StudyViewModel.forDeck(
      cards: [_card('1', CardStatus.known), _card('2', CardStatus.known)],
      onStatusChange: record,
    );
    expect(allKnown.total, 2);
  });

  test('restart resets the counters', () {
    final vm = StudyViewModel(
      cards: [_card('1', CardStatus.newCard)],
      onStatusChange: record,
    );
    vm.markKnown();
    expect(vm.finished, isTrue);

    vm.restart();
    expect(vm.finished, isFalse);
    expect(vm.knownCount, 0);
    expect(vm.position, 1);
  });

  test('an empty deck is finished immediately', () {
    final vm = StudyViewModel(cards: const [], onStatusChange: record);
    expect(vm.finished, isTrue);
    expect(vm.total, 0);
    expect(vm.progress, 0);
  });
}
