import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/connectivity_view_model.dart';

/// Short message at the bottom of the screen.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// "Saved" message. Offline it also tells the user the change will sync later.
void showSavedMessage(BuildContext context, String what) {
  final online = context.read<ConnectivityViewModel>().online;
  showMessage(
    context,
    online
        ? '$what saved'
        : '$what saved on this device. It will sync when you are back online.',
  );
}
