import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'views/setup_required_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final options = DefaultFirebaseOptions.currentPlatform;
  if (options.apiKey == 'REPLACE_ME') {
    // flutterfire configure has not been run yet.
    runApp(const SetupRequiredApp());
    return;
  }

  await Firebase.initializeApp(options: options);

  // Offline support: Firestore keeps a copy of the data on the phone.
  // Reads work without internet, and writes are queued and sent later.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const StudyBuddyApp());
}
