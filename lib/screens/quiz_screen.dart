import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_state.dart';
import 'results_screen.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final q     = state.currentQuestion;
    final theme = Theme.of(context);
    final cs    = theme.colorScheme;

    if (q == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${state.questionNumber} / ${state.totalQuestions}',
          style: theme.textTheme.titleLarge,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.bolt, color: Colors.amber, size: 20),
                Text(
                  ' ${state.score}',
                  style: theme.textTheme.titleLarge?.copyWith(color: cs.primary),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Progress bar
            LinearProgressIndicator(
              value: state.questionNumber / state.totalQuestions,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: cs.surfaceContainerHighest,
              color: cs.primary,
            ),
            const SizedBox(height: 8),
            if (state.streak >= 3)
              Text(
                '🔥 ${state.streak} streak!',
                style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.w700),
              ),
            const Spacer(),
            // Question card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(
                q.expression,
                textAlign: TextAlign.center,
                style: theme.textTheme.displayLarge?.copyWith(color: cs.onPrimaryContainer),
              ),
            ),
            const Spacer(),
            // Answer choices grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.4,
              children: q.choices.map((choice) {
                return _AnswerButton(
                  value: choice,
                  correctAnswer: q.correctAnswer,
                  revealed: state.answerRevealed,
                  onTap: state.answerRevealed
                      ? null
                      : () => context.read<GameState>().submitAnswer(choice),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            if (state.answerRevealed)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    if (state.isRoundComplete) {
                      state.saveHighScore();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const ResultsScreen()),
                      );
                    } else {
                      context.read<GameState>().nextQuestion();
                    }
                  },
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(state.isRoundComplete ? 'See Results' : 'Next →'),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  final int value;
  final int correctAnswer;
  final bool revealed;
  final VoidCallback? onTap;

  const _AnswerButton({
    required this.value,
    required this.correctAnswer,
    required this.revealed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Color bg = cs.surfaceContainerHighest;
    Color fg = cs.onSurface;

    if (revealed) {
      if (value == correctAnswer) {
        bg = Colors.green.shade400;
        fg = Colors.white;
      } else {
        bg = cs.errorContainer;
        fg = cs.onErrorContainer;
      }
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: Text(
              '$value',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}
