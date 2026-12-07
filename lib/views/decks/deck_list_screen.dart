import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/deck.dart';
import '../../viewmodels/card_view_model.dart';
import '../../viewmodels/deck_view_model.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/deck_tile.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/snack_messages.dart';
import 'deck_detail_screen.dart';
import 'deck_form_screen.dart';

/// Home tab: all decks, with search, create, edit and delete.
class DeckListScreen extends StatelessWidget {
  const DeckListScreen({super.key});

  void _openForm(BuildContext context, {Deck? deck}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DeckFormScreen(deck: deck)),
    );
  }

  void _openDeck(BuildContext context, Deck deck) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeckDetailScreen(deckId: deck.id),
      ),
    );
  }

  Future<void> _deleteDeck(BuildContext context, Deck deck) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete "${deck.title}"?',
      message: 'This deck and all of its cards will be deleted.',
    );
    if (!confirmed || !context.mounted) return;

    final vm = context.read<DeckViewModel>();
    final ok = await vm.deleteDeck(deck.id);
    if (!context.mounted) return;
    showMessage(context, ok ? 'Deck deleted' : (vm.error ?? 'Could not delete the deck.'));
  }

  @override
  Widget build(BuildContext context) {
    final decksVm = context.watch<DeckViewModel>();
    final cardsVm = context.watch<CardViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('My decks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('New deck'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              onChanged: decksVm.setQuery,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search decks',
                isDense: true,
              ),
            ),
          ),
          Expanded(child: _buildBody(context, decksVm, cardsVm)),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    DeckViewModel decksVm,
    CardViewModel cardsVm,
  ) {
    if (decksVm.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (decksVm.loadError != null && decksVm.allDecks.isEmpty) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load your decks',
        message: decksVm.loadError!,
      );
    }
    if (decksVm.allDecks.isEmpty) {
      return const EmptyState(
        icon: Icons.style_outlined,
        title: 'No decks yet',
        message: 'Tap "New deck" to create your first set of flashcards.',
      );
    }

    final decks = decksVm.decks;
    if (decks.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'No matching decks',
        message: 'Try a different search.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      itemCount: decks.length,
      itemBuilder: (context, index) {
        final deck = decks[index];
        return DeckTile(
          deck: deck,
          totalCards: cardsVm.countFor(deck.id),
          knownCards: cardsVm.knownFor(deck.id),
          onTap: () => _openDeck(context, deck),
          onEdit: () => _openForm(context, deck: deck),
          onDelete: () => _deleteDeck(context, deck),
        );
      },
    );
  }
}
