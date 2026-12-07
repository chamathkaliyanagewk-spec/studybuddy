import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Shown instead of the app until `flutterfire configure` has been run.
class SetupRequiredApp extends StatelessWidget {
  const SetupRequiredApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        appBar: AppBar(title: const Text('Firebase setup required')),
        body: const Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'StudyBuddy needs your own Firebase project.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 16),
              Text('1. Create a project in the Firebase console.'),
              SizedBox(height: 8),
              Text('2. Turn on Authentication > Email/Password.'),
              SizedBox(height: 8),
              Text('3. Create a Cloud Firestore database.'),
              SizedBox(height: 8),
              Text('4. In the project folder run: flutterfire configure'),
              SizedBox(height: 8),
              Text('5. Stop the app and run it again.'),
              SizedBox(height: 16),
              Text('See README.md for the full step-by-step guide.'),
            ],
          ),
        ),
      ),
    );
  }
}
