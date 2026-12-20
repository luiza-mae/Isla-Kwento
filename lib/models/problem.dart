class MathProblem {
  final int firstNumber;
  final int secondNumber;
  final String objectEmoji;
  final String objectName;
  final String context;

  const MathProblem({
    required this.firstNumber,
    required this.secondNumber,
    required this.objectEmoji,
    required this.objectName,
    required this.context,
  });

  int get answer => firstNumber + secondNumber;
}
