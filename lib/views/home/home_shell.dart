import 'package:flutter/material.dart';

import '../decks/deck_list_screen.dart';

/// The signed-in screen. Navigation tabs are added in a later commit.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const DeckListScreen();
  }
}
