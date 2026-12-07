import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/card_view_model.dart';
import '../viewmodels/connectivity_view_model.dart';
import '../viewmodels/deck_view_model.dart';

/// Strip shown above the content when the phone is offline, or when changes
/// are still being sent to the server. It hides itself when everything is synced.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityViewModel>().online;
    final pending = context.watch<DeckViewModel>().hasPendingWrites ||
        context.watch<CardViewModel>().hasPendingWrites;

    if (online && !pending) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final offline = !online;
    final background =
        offline ? scheme.errorContainer : scheme.secondaryContainer;
    final foreground =
        offline ? scheme.onErrorContainer : scheme.onSecondaryContainer;

    return Material(
      color: background,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(offline ? Icons.cloud_off : Icons.sync, color: foreground, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                offline
                    ? 'You are offline. Changes are saved on this device and '
                        'will sync when you reconnect.'
                    : 'Syncing your changes...',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
