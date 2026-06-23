import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_state.dart';
import 'home_screen.dart';
import 'quiz_screen.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final theme = Theme.of(context);
    final cs    = theme.colorScheme;

    final pct = (state.accuracy * 100).round();
    final emoji = pct == 100
        ? '🏆'
        : pct >= 80
            ? '⭐'
            : pct >= 60
                ? '💪'
                : '📚';

    return Scaffold(
      backgroundColor: cs.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 72)),
              const SizedBox(height: 16),
              Text(
                '$pct%',
                style: theme.textTheme.displayLarge?.copyWith(color: cs.onPrimary),
              ),
              Text(
                '${state.totalCorrect} / ${state.totalAnswered} correct',
                style: theme.textTheme.bodyLarge?.copyWith(color: cs.onPrimary.withOpacity(0.8)),
              ),
              const SizedBox(height: 32),
              _StatCard(label: 'Score', value: '${state.score}', icon: Icons.bolt),
              const SizedBox(height: 12),
              _StatCard(label: 'Best streak', value: '${state.bestStreak}', icon: Icons.local_fire_department),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    context.read<GameState>().startRound();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.onPrimary,
                    foregroundColor: cs.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('⚡ Play Again'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (_) => false,
                ),
                child: Text('Home', style: TextStyle(color: cs.onPrimary, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: cs.onPrimary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: cs.onPrimary),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: cs.onPrimary, fontSize: 16)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(color: cs.onPrimary, fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
