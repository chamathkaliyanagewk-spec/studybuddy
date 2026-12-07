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
import 'views/auth/login_screen.dart';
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

/// Chooses between the login screen and the signed-in app.
///
/// The providers that depend on the user (Firestore data) are placed ABOVE
/// MaterialApp. Screens opened with Navigator.push live under MaterialApp,
/// so this is what lets every screen read DeckViewModel and CardViewModel.
/// Logging out removes these providers, which closes the Firestore streams.
class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthViewModel, String?>((vm) => vm.user?.uid);
    if (uid == null) return const _App(home: LoginScreen());

    return MultiProvider(
      key: ValueKey(uid),
      providers: [
        Provider<FirestoreService>(create: (_) => FirestoreService(uid: uid)),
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
