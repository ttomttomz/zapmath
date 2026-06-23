import 'dart:math';
import '../models/question.dart';
import '../models/game_state.dart';

class QuestionGenerator {
  static final _rng = Random();

  static List<Question> generate({
    required int count,
    required Difficulty difficulty,
    required Set<Operation> operations,
  }) {
    final ops = operations.toList();
    return List.generate(count, (_) {
      final op = ops[_rng.nextInt(ops.length)];
      return _makeQuestion(op, difficulty);
    });
  }

  static Question _makeQuestion(Operation op, Difficulty difficulty) {
    final (min, max) = _range(op, difficulty);

    int a, b, answer;

    switch (op) {
      case Operation.addition:
        a = _rand(min, max);
        b = _rand(min, max);
        answer = a + b;

      case Operation.subtraction:
        a = _rand(min, max);
        b = _rand(min, a); // ensure non-negative result
        answer = a - b;

      case Operation.multiplication:
        a = _rand(min, max);
        b = _rand(min, max);
        answer = a * b;

      case Operation.division:
        // Generate b first, then a = b × quotient so division is exact.
        b = _rand(max(2, min), max);
        final quotient = _rand(1, max);
        a = b * quotient;
        answer = quotient;
    }

    return Question(
      a: a,
      b: b,
      operation: op,
      correctAnswer: answer,
      choices: _buildChoices(answer, op, difficulty),
    );
  }

  // (min, max) operand ranges per difficulty
  static (int, int) _range(Operation op, Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return op == Operation.multiplication ? (1, 5) : (1, 10);
      case Difficulty.medium:
        return op == Operation.multiplication ? (1, 10) : (1, 50);
      case Difficulty.hard:
        return op == Operation.multiplication ? (1, 12) : (1, 100);
    }
  }

  static int _rand(int min, int max) =>
      min + _rng.nextInt(max - min + 1);

  static List<int> _buildChoices(int correct, Operation op, Difficulty difficulty) {
    final spread = difficulty == Difficulty.easy ? 5 : 10;
    final wrong = <int>{};

    while (wrong.length < 3) {
      final delta = _rng.nextInt(spread) + 1;
      final candidate = _rng.nextBool() ? correct + delta : correct - delta;
      if (candidate != correct && candidate >= 0) wrong.add(candidate);
    }

    return ([correct, ...wrong])..shuffle(_rng);
  }
}
