import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/study_stats.dart';
import '../../viewmodels/card_view_model.dart';
import '../../viewmodels/deck_view_model.dart';
import '../../widgets/empty_state.dart';

/// Progress tab: overall mastery, totals and progress of each deck.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final decks = context.watch<DeckViewModel>().allDecks;
    final cards = context.watch<CardViewModel>().allCards;
    final stats = StudyStats.from(decks, cards);

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: stats.totalDecks == 0
          ? const EmptyState(
              icon: Icons.insights_outlined,
              title: 'Nothing to show yet',
              message: 'Create a deck and study some cards to see your progress.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _MasteryCard(stats: stats),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        icon: Icons.style_outlined,
                        label: 'Decks',
                        value: '${stats.totalDecks}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.layers_outlined,
                        label: 'Cards',
                        value: '${stats.totalCards}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.check_circle_outline,
                        label: 'Known',
                        value: '${stats.knownCards}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Progress by deck',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final progress in stats.deckProgress)
                  _DeckProgressRow(progress: progress),
              ],
            ),
    );
  }
}

class _MasteryCard extends StatelessWidget {
  const _MasteryCard({required this.stats});

  final StudyStats stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 88,
              height: 88,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: stats.masteryFraction,
                    strokeWidth: 9,
                  ),
                  Center(
                    child: Text(
                      '${stats.masteryPercent}%',
                      style: textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Overall mastery', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('${stats.knownCards} of ${stats.totalCards} cards known'),
                  const SizedBox(height: 2),
                  Text(
                    'Learning: ${stats.learningCards}   New: ${stats.newCards}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 6),
            Text(value, style: textTheme.titleLarge),
            Text(label, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _DeckProgressRow extends StatelessWidget {
  const _DeckProgressRow({required this.progress});

  final DeckProgress progress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  progress.deck.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('${progress.known}/${progress.total}'),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress.fraction,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}
