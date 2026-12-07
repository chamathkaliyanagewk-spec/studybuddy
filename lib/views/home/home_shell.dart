import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_view_model.dart';

/// Temporary signed-in screen. The real home screen is built in later commits.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('StudyBuddy')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Signed in as ${auth.email}'),
            const SizedBox(height: 16),
            FilledButton(onPressed: auth.signOut, child: const Text('Log out')),
          ],
        ),
      ),
    );
  }
}
