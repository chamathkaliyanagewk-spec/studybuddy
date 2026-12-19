import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'services/auth_service.dart';
import 'services/connectivity_service.dart';
import 'services/firestore_service.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/card_view_model.dart';
import 'viewmodels/connectivity_view_model.dart';
import 'viewmodels/deck_view_model.dart';
import 'views/home/home_shell.dart';

class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<ConnectivityService>(create: (_) => ConnectivityService()),
        ChangeNotifierProvider<AuthViewModel>(
          lazy: false,
          create: (context) => AuthViewModel(context.read<AuthService>()),
        ),
        ChangeNotifierProvider<ConnectivityViewModel>(
          lazy: false,
          create: (context) =>
              ConnectivityViewModel(context.read<ConnectivityService>()),
        ),
      ],
      child: const _AppRoot(),
    );
  }
}

/// Shows a start screen until the guest is signed in, then the real app.
///
/// The providers that depend on the user (Firestore data) are placed ABOVE
/// MaterialApp. Screens opened with Navigator.push live under MaterialApp,
/// so this is what lets every screen read DeckViewModel and CardViewModel.
class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final user = auth.user;

    if (user == null) {
      return _App(
        home: _StartScreen(
          busy: auth.busy,
          error: auth.error,
          onRetry: auth.retry,
        ),
      );
    }

    return MultiProvider(
      key: ValueKey(user.uid),
      providers: [
        Provider<FirestoreService>(
          create: (_) => FirestoreService(uid: user.uid),
        ),
        ChangeNotifierProvider<DeckViewModel>(
          lazy: false,
          create: (context) => DeckViewModel(context.read<FirestoreService>()),
        ),
        ChangeNotifierProvider<CardViewModel>(
          lazy: false,
          create: (context) => CardViewModel(context.read<FirestoreService>()),
        ),
      ],
      child: const _App(home: HomeShell()),
    );
  }
}

class _App extends StatelessWidget {
  const _App({required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: home,
    );
  }
}

/// Shown for a moment while the app signs in, or when that failed.
class _StartScreen extends StatelessWidget {
  const _StartScreen({
    required this.busy,
    required this.error,
    required this.onRetry,
  });

  final bool busy;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.style, size: 72, color: scheme.primary),
                const SizedBox(height: 12),
                Text(
                  AppConstants.appName,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                if (busy) ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  const Text('Setting things up...'),
                ] else if (error != null) ...[
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.error),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}