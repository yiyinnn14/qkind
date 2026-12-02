class Answer {
  final String id;
  final String questionId;
  final String playerId;
  final String answerText;
  final DateTime submittedAt;
  final bool? isCorrect;

  Answer({
    required this.id,
    required this.questionId,
    required this.playerId,
    required this.answerText,
    required this.submittedAt,
    this.isCorrect,
  });
}
