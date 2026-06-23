import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_state.dart';
import '../models/question.dart';
import 'quiz_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs    = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              Text('⚡ ZapMath', style: theme.textTheme.displayMedium?.copyWith(color: cs.onPrimary)),
              const SizedBox(height: 8),
              Text(
                'Train your brain, one zap at a time!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: cs.onPrimary.withOpacity(0.8)),
              ),
              const Spacer(),
              _DifficultySelector(),
              const SizedBox(height: 32),
              _OperationSelector(),
              const Spacer(),
              _PlayButton(),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
                icon: Icon(Icons.settings, color: cs.onPrimary),
                label: Text('Settings', style: TextStyle(color: cs.onPrimary)),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultySelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final cs    = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Difficulty', style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        SegmentedButton<Difficulty>(
          segments: Difficulty.values.map((d) => ButtonSegment(
            value: d,
            label: Text(d.name[0].toUpperCase() + d.name.substring(1)),
          )).toList(),
          selected: {state.difficulty},
          onSelectionChanged: (s) {
            state.difficulty = s.first;
          },
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return cs.onPrimary;
              return cs.primary.withOpacity(0.3);
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return cs.primary;
              return cs.onPrimary;
            }),
          ),
        ),
      ],
    );
  }
}

class _OperationSelector extends StatelessWidget {
  static const _ops = [
    (Operation.addition,       '＋', 'Add'),
    (Operation.subtraction,    '－', 'Sub'),
    (Operation.multiplication, '✕',  'Mul'),
    (Operation.division,       '÷',  'Div'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final cs    = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Operations', style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: _ops.map((rec) {
            final (op, symbol, label) = rec;
            final selected = state.activeOperations.contains(op);
            return FilterChip(
              label: Text('$symbol $label'),
              selected: selected,
              onSelected: (on) {
                final next = {...state.activeOperations};
                if (on) {
                  next.add(op);
                } else if (next.length > 1) {
                  next.remove(op);
                }
                state.activeOperations = next;
                state.notifyListeners();
              },
              selectedColor: cs.onPrimary,
              backgroundColor: cs.primary.withOpacity(0.3),
              labelStyle: TextStyle(
                color: selected ? cs.primary : cs.onPrimary,
                fontWeight: FontWeight.w600,
              ),
              checkmarkColor: cs.primary,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _PlayButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.read<GameState>();
    final cs    = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: () {
          state.startRound();
          Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen()));
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.onPrimary,
          foregroundColor: cs.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        child: const Text('⚡ Play'),
      ),
    );
  }
}
