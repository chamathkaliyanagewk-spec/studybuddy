import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/deck.dart';
import '../../models/flash_card.dart';
import '../../viewmodels/card_view_model.dart';
import '../../viewmodels/deck_view_model.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/snack_messages.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/sync_chip.dart';
import '../cards/card_form_screen.dart';
import '../study/quiz_screen.dart';
import '../study/study_screen.dart';
import 'deck_form_screen.dart';

/// Shows one deck and its cards. Cards can be searched, added, edited and deleted.
class DeckDetailScreen extends StatefulWidget {
  const DeckDetailScreen({super.key, required this.deckId});

  final String deckId;

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  String _query = '';

  void _openCardForm(BuildContext context, {FlashCard? card}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CardFormScreen(deckId: widget.deckId, card: card),
      ),
    );
  }

  Future<void> _onMenu(BuildContext context, String action, Deck deck) async {
    switch (action) {
      case 'edit':
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => DeckFormScreen(deck: deck)),
        );
      case 'reset':
        await _resetProgress(context, deck);
      case 'delete':
        await _deleteDeck(context, deck);
    }
  }

  Future<void> _resetProgress(BuildContext context, Deck deck) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Reset progress?',
      message: 'Every card in "${deck.title}" will be marked as New again.',
      confirmLabel: 'Reset',
    );
    if (!confirmed || !context.mounted) return;

    final vm = context.read<CardViewModel>();
    final ok = await vm.resetDeckProgress(deck.id);
    if (!context.mounted) return;
    showMessage(
      context,
      ok ? 'Progress reset' : (vm.error ?? 'Could not reset progress.'),
    );
  }

  Future<void> _deleteDeck(BuildContext context, Deck deck) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete "${deck.title}"?',
      message: 'This deck and all of its cards will be deleted.',
    );
    if (!confirmed || !context.mounted) return;

    // Keep what we need, because this screen is closed before the delete runs.
    final vm = context.read<DeckViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();

    final ok = await vm.deleteDeck(deck.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Deck deleted' : (vm.error ?? 'Could not delete the deck.'),
        ),
      ),
    );
  }

  Future<void> _deleteCard(BuildContext context, FlashCard card) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete this card?',
      message: card.question,
    );
    if (!confirmed || !context.mounted) return;

    final vm = context.read<CardViewModel>();
    final ok = await vm.deleteCard(card.id);
    if (!context.mounted) return;
    showMessage(
      context,
      ok ? 'Card deleted' : (vm.error ?? 'Could not delete the card.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deck = context.watch<DeckViewModel>().byId(widget.deckId);
    final cardsVm = context.watch<CardViewModel>();

    if (deck == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.delete_outline,
          title: 'Deck not found',
          message: 'This deck may have been deleted.',
        ),
      );
    }

    final allCards = cardsVm.cardsForDeck(deck.id);
    final cards = cardsVm.cardsForDeck(deck.id, query: _query);
    final known = cardsVm.knownFor(deck.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(deck.title),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) => _onMenu(context, action, deck),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit deck')),
              PopupMenuItem(value: 'reset', child: Text('Reset progress')),
              PopupMenuItem(value: 'delete', child: Text('Delete deck')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCardForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add card'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (deck.description.isNotEmpty) ...[
                    Text(deck.description),
                    const SizedBox(height: 12),
                  ],
                  LinearProgressIndicator(
                    value: allCards.isEmpty ? 0 : known / allCards.length,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 6),
                  Text('$known of ${allCards.length} cards known'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: allCards.isEmpty
                              ? null
                              : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => StudyScreen(
                                        deckId: deck.id,
                                        deckTitle: deck.title,
                                      ),
                                    ),
                                  ),
                          icon: const Icon(Icons.school_outlined),
                          label: const Text('Study'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: allCards.length < 2
                              ? null
                              : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => QuizScreen(
                                        deckId: deck.id,
                                        deckTitle: deck.title,
                                      ),
                                    ),
                                  ),
                          icon: const Icon(Icons.quiz_outlined),
                          label: const Text('Quiz'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (allCards.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search cards',
                    isDense: true,
                  ),
                ),
              ),
            Expanded(child: _buildCards(context, allCards, cards)),
            const OfflineBanner(),
          ],
        ),
      ),
    );
  }

  Widget _buildCards(
    BuildContext context,
    List<FlashCard> allCards,
    List<FlashCard> cards,
  ) {
    if (allCards.isEmpty) {
      return const EmptyState(
        icon: Icons.note_add_outlined,
        title: 'No cards yet',
        message: 'Tap "Add card" to write your first question and answer.',
      );
    }
    if (cards.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'No matching cards',
        message: 'Try a different search.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            onTap: () => _openCardForm(context, card: card),
            title: Text(
              card.question,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                card.answer,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (card.pendingSync) ...[
                  const SyncChip(),
                  const SizedBox(width: 6),
                ],
                StatusChip(status: card.status),
                PopupMenuButton<String>(
                  tooltip: 'Card options',
                  onSelected: (value) {
                    if (value == 'edit') _openCardForm(context, card: card);
                    if (value == 'delete') _deleteCard(context, card);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}