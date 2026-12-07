import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/card_view_model.dart';
import '../../viewmodels/study_view_model.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/flash_card_widget.dart';

/// Study mode: flip each card, then mark it "Got it" or "Again".
class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key, required this.deckId, required this.deckTitle});

  final String deckId;
  final String deckTitle;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<StudyViewModel>(
      create: (context) {
        final cards = context.read<CardViewModel>();
        return StudyViewModel.forDeck(
          cards: cards.cardsForDeck(deckId),
          onStatusChange: cards.setStatus,
        );
      },
      child: _StudyView(deckTitle: deckTitle),
    );
  }
}

class _StudyView extends StatelessWidget {
  const _StudyView({required this.deckTitle});

  final String deckTitle;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StudyViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(deckTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: vm.finished ? _Summary(vm: vm) : _CardPage(vm: vm),
        ),
      ),
    );
  }
}

class _CardPage extends StatelessWidget {
  const _CardPage({required this.vm});

  final StudyViewModel vm;

  @override
  Widget build(BuildContext context) {
    final card = vm.current!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: vm.progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 8),
        Text(
          'Card ${vm.position} of ${vm.total}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Expanded(
          child: Center(
            child: FlashCardWidget(
              // A new key per card makes a fresh widget that starts on the
              // question side instead of flipping back with the old card.
              key: ValueKey(card.id),
              question: card.question,
              answer: card.answer,
              showAnswer: vm.showAnswer,
              onTap: vm.flip,
            ),
          ),
        ),
        if (vm.showAnswer)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: vm.markAgain,
                  icon: const Icon(Icons.replay),
                  label: const Text('Again'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: vm.markKnown,
                  icon: const Icon(Icons.check),
                  label: const Text('Got it'),
                ),
              ),
            ],
          )
        else
          const SizedBox(
            height: 40,
            child: Center(child: Text('Tap the card to see the answer')),
          ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.vm});

  final StudyViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.total == 0) {
      return const EmptyState(
        icon: Icons.note_add_outlined,
        title: 'No cards to study',
        message: 'Add some cards to this deck first.',
      );
    }

    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.emoji_events_outlined, size: 72, color: scheme.primary),
        const SizedBox(height: 16),
        Text(
          'Session complete',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Got it: ${vm.knownCount}   |   Again: ${vm.againCount}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        FilledButton(onPressed: vm.restart, child: const Text('Study again')),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to deck'),
        ),
      ],
    );
  }
}
