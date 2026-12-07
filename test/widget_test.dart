import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/widgets/flash_card_widget.dart';

void main() {
  testWidgets('FlashCardWidget shows the question, then the answer after a tap',
      (tester) async {
    var showAnswer = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => FlashCardWidget(
              question: 'What is the capital of Sri Lanka?',
              answer: 'Sri Jayawardenepura Kotte',
              showAnswer: showAnswer,
              onTap: () => setState(() => showAnswer = !showAnswer),
            ),
          ),
        ),
      ),
    );

    expect(find.text('What is the capital of Sri Lanka?'), findsOneWidget);
    expect(find.text('Sri Jayawardenepura Kotte'), findsNothing);

    await tester.tap(find.byType(FlashCardWidget));
    await tester.pumpAndSettle();

    expect(find.text('Sri Jayawardenepura Kotte'), findsOneWidget);
    expect(find.text('What is the capital of Sri Lanka?'), findsNothing);
  });
}
