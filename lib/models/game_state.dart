import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'question.dart';
import '../utils/question_generator.dart';

enum Difficulty { easy, medium, hard }

class GameState extends ChangeNotifier {
  Difficulty difficulty = Difficulty.easy;
  Set<Operation> activeOperations = {Operation.addition};

  int score = 0;
  int streak = 0;
  int bestStreak = 0;
  int totalAnswered = 0;
  int totalCorrect = 0;

  List<Question> _queue = [];
  int _currentIndex = 0;
  bool _answerRevealed = false;

  Question? get currentQuestion =>
      _queue.isNotEmpty ? _queue[_currentIndex] : null;

  bool get answerRevealed => _answerRevealed;

  double get accuracy =>
      totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;

  // Starts a new round of [count] questions.
  void startRound({int count = 10}) {
    _queue = QuestionGenerator.generate(
      count: count,
      difficulty: difficulty,
      operations: activeOperations,
    );
    _currentIndex = 0;
    _answerRevealed = false;
    score = 0;
    streak = 0;
    totalAnswered = 0;
    totalCorrect = 0;
    notifyListeners();
  }

  void submitAnswer(int chosen) {
    if (_answerRevealed) return;
    _answerRevealed = true;
    totalAnswered++;

    final correct = currentQuestion!.correctAnswer;
    if (chosen == correct) {
      totalCorrect++;
      streak++;
      if (streak > bestStreak) bestStreak = streak;
      score += _pointsForDifficulty();
    } else {
      streak = 0;
    }
    notifyListeners();
  }

  void nextQuestion() {
    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      _answerRevealed = false;
      notifyListeners();
    }
  }

  bool get isRoundComplete => _currentIndex >= _queue.length - 1 && _answerRevealed;
  int get questionNumber  => _currentIndex + 1;
  int get totalQuestions  => _queue.length;

  int _pointsForDifficulty() {
    switch (difficulty) {
      case Difficulty.easy:   return 10;
      case Difficulty.medium: return 20;
      case Difficulty.hard:   return 30;
    }
  }

  Future<void> saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'high_score_${difficulty.name}';
    final current = prefs.getInt(key) ?? 0;
    if (score > current) await prefs.setInt(key, score);
  }

  Future<int> getHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('high_score_${difficulty.name}') ?? 0;
  }
}
