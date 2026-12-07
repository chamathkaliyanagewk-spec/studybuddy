import 'package:flutter/material.dart';

import '../models/flash_card.dart';

/// Coloured label showing whether a card is New, Learning or Known.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final CardStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      CardStatus.known => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      CardStatus.learning => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
      CardStatus.newCard => (
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: foreground),
      ),
    );
  }
}
