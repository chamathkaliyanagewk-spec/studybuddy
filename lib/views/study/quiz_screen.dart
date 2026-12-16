import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/card_view_model.dart';
import '../../viewmodels/quiz_view_model.dart';
import '../../widgets/empty_state.dart';

/// Multiple-choice quiz made from the cards of one deck.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key, required this.deckId, required this.deckTitle});

  final String deckId;
  final String deckTitle;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<QuizViewModel>(
      create: (context) => QuizViewModel(
        cards: context.read<CardViewModel>().cardsForDeck(deckId),
      ),
      child: _QuizView(deckTitle: deckTitle),
    );
  }
}

class _QuizView extends StatelessWidget {
  const _QuizView({required this.deckTitle});

  final String deckTitle;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QuizViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text('$deckTitle quiz')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: vm.isEmpty
              ? const EmptyState(
                  icon: Icons.quiz_outlined,
                  title: 'Not enough cards for a quiz',
                  message: 'Add at least 2 cards with different answers.',
                )
              : vm.finished
                  ? _Result(vm: vm)
                  : _QuestionPage(vm: vm),
        ),
      ),
    );
  }
}

class _QuestionPage extends StatelessWidget {
  const _QuestionPage({required this.vm});

  final QuizViewModel vm;

  /// Colours and icon of one answer button, before and after answering.
  Widget _option(ColorScheme scheme, int index) {
    final question = vm.current!;
    Color background = scheme.surfaceContainerHighest;
    Color foreground = scheme.onSurface;
    IconData? icon;

    if (vm.answered) {
      if (index == question.correctIndex) {
        background = scheme.tertiaryContainer;
        foreground = scheme.onTertiaryContainer;
        icon = Icons.check_circle;
      } else if (index == vm.selectedIndex) {
        background = scheme.errorContainer;
        foreground = scheme.onErrorContainer;
        icon = Icons.cancel;
      } else {
        foreground = scheme.onSurfaceVariant;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _OptionTile(
        text: question.options[index],
        background: background,
        foreground: foreground,
        icon: icon,
        onTap: vm.answered ? null : () => vm.select(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = vm.current!;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: vm.progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 8),
        Text(
          'Question ${vm.position} of ${vm.total}   |   Score: ${vm.score}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Text(
                  question.question,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                for (var i = 0; i < question.options.length; i++)
                  _option(scheme, i),
              ],
            ),
          ),
        ),
        if (vm.answered)
          FilledButton(
            onPressed: vm.next,
            child: Text(vm.isLastQuestion ? 'See result' : 'Next question'),
          )
        else
          const SizedBox(
            height: 40,
            child: Center(child: Text('Choose an answer')),
          ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.text,
    required this.background,
    required this.foreground,
    required this.icon,
    required this.onTap,
  });

  final String text;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: foreground),
                ),
              ),
              if (icon != null) Icon(icon, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.vm});

  final QuizViewModel vm;

  String get _message {
    if (vm.percent >= 80) return 'Great job!';
    if (vm.percent >= 50) return 'Good effort. Keep practising.';
    return 'Try study mode first, then take the quiz again.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.emoji_events_outlined, size: 72, color: scheme.primary),
        const SizedBox(height: 16),
        Text(
          'Quiz complete',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'You scored ${vm.score} out of ${vm.total} (${vm.percent}%)',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(_message, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        FilledButton(onPressed: vm.restart, child: const Text('Try again')),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to deck'),
        ),
      ],
    );
  }
}