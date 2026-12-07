import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/card_view_model.dart';
import '../../viewmodels/connectivity_view_model.dart';
import '../../viewmodels/deck_view_model.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/snack_messages.dart';

/// Profile tab: account details, connection and sync status, log out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Log out?',
      message: 'Changes that have not synced yet stay on this phone and '
          'will sync the next time you log in with internet.',
      confirmLabel: 'Log out',
    );
    if (!confirmed || !context.mounted) return;
    await context.read<AuthViewModel>().signOut();
  }

  Future<void> _sendReset(BuildContext context) async {
    final vm = context.read<AuthViewModel>();
    final ok = await vm.sendPasswordReset(vm.email);
    if (!context.mounted) return;
    showMessage(
      context,
      ok ? 'Password reset email sent.' : (vm.error ?? 'Could not send email.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final online = context.watch<ConnectivityViewModel>().online;
    final pending = context.watch<DeckViewModel>().pendingCount +
        context.watch<CardViewModel>().pendingCount;
    final scheme = Theme.of(context).colorScheme;
    final initial = auth.displayName.isEmpty
        ? '?'
        : auth.displayName.substring(0, 1).toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                initial,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            auth.displayName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(auth.email, textAlign: TextAlign.center),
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
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _sendReset(context),
            icon: const Icon(Icons.lock_reset),
            label: const Text('Send password reset email'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
