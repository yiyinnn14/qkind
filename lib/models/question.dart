class Question {
  final String id;
  final String roomPin;
  final String questionText;
  final String type;
  final List<String> options;
  final String correctAnswer;

  Question({
    required this.id,
    required this.roomPin,
    required this.questionText,
    required this.type,
    this.options = const [],
    required this.correctAnswer,
  });
}
