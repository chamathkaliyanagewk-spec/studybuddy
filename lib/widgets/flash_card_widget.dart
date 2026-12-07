import 'dart:math' as math;

import 'package:flutter/material.dart';

/// CUSTOM WIDGET: a flashcard that flips in 3D when it is tapped.
///
/// The widget does not keep its own state. The parent decides which side is
/// visible ([showAnswer]) and is told about taps through [onTap]. This keeps
/// the logic in the view model and makes the widget easy to test.
class FlashCardWidget extends StatelessWidget {
  const FlashCardWidget({
    super.key,
    required this.question,
    required this.answer,
    required this.showAnswer,
    required this.onTap,
    this.height = 300,
  });

  final String question;
  final String answer;
  final bool showAnswer;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      hint: 'Tap to flip the card',
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: showAnswer ? 1 : 0),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          builder: (context, value, _) {
            final isBack = value > 0.5;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateY(value * math.pi),
              child: isBack
                  // The back is drawn mirrored so the text is not reversed.
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _face(
                        context,
                        label: 'ANSWER',
                        text: answer,
                        background: scheme.tertiaryContainer,
                        foreground: scheme.onTertiaryContainer,
                      ),
                    )
                  : _face(
                      context,
                      label: 'QUESTION',
                      text: question,
                      background: scheme.primaryContainer,
                      foreground: scheme.onPrimaryContainer,
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _face(
    BuildContext context, {
    required String label,
    required String text,
    required Color background,
    required Color foreground,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: foreground,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(color: foreground),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
