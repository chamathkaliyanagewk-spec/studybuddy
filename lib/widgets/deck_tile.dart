import 'package:flutter/material.dart';

import '../models/deck.dart';
import 'sync_chip.dart';

/// One row of the deck list: title, description, progress bar and a menu.
class DeckTile extends StatelessWidget {
  const DeckTile({
    super.key,
    required this.deck,
    required this.totalCards,
    required this.knownCards,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Deck deck;
  final int totalCards;
  final int knownCards;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fraction = totalCards == 0 ? 0.0 : knownCards / totalCards;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      deck.title,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (deck.pendingSync) ...[
                    const SyncChip(),
                    const SizedBox(width: 4),
                  ],
                  PopupMenuButton<String>(
                    tooltip: 'Deck options',
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ],
              ),
              if (deck.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 12, bottom: 8),
                  child: Text(
                    deck.description,
                    style: textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                totalCards == 0
                    ? 'No cards yet'
                    : '$knownCards of $totalCards cards known',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
