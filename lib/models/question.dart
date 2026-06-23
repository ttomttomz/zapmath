enum Operation { addition, subtraction, multiplication, division }

extension OperationLabel on Operation {
  String get symbol {
    switch (this) {
      case Operation.addition:       return '+';
      case Operation.subtraction:    return '−';
      case Operation.multiplication: return '×';
      case Operation.division:       return '÷';
    }
  }
}

class Question {
  final int a;
  final int b;
  final Operation operation;
  final int correctAnswer;
  final List<int> choices; // 4 shuffled options

  const Question({
    required this.a,
    required this.b,
    required this.operation,
    required this.correctAnswer,
    required this.choices,
  });

  String get expression => '$a ${operation.symbol} $b';
}
