import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/card_view_model.dart';
import '../../viewmodels/connectivity_view_model.dart';
import '../../viewmodels/deck_view_model.dart';

/// Profile tab: connection status, sync status and a summary of the library.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityViewModel>().online;
    final decksVm = context.watch<DeckViewModel>();
    final cardsVm = context.watch<CardViewModel>();
    final pending = decksVm.pendingCount + cardsVm.pendingCount;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                Icons.person,
                size: 40,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Guest student',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text(
            'No sign-up needed. Your decks are saved on this phone '
            'and synced to the cloud.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(online ? Icons.wifi : Icons.wifi_off),
                  title: const Text('Connection'),
                  subtitle: Text(online ? 'Online' : 'Offline'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    pending == 0 ? Icons.cloud_done_outlined : Icons.sync,
                  ),
                  title: const Text('Sync status'),
                  subtitle: Text(
                    pending == 0
                        ? 'Everything is saved to the cloud'
                        : '$pending change${pending == 1 ? '' : 's'} waiting to sync',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.style_outlined),
                  title: const Text('Your library'),
                  subtitle: Text(
                    '${decksVm.allDecks.length} decks, '
                    '${cardsVm.allCards.length} cards',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}