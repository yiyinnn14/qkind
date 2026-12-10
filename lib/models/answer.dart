class Answer {
  final String id;
  final String questionId;
  final String playerId;
  final String answerText;
  final DateTime submittedAt;
  final bool? isCorrect;

  final String? roomPin;
  final String? playerName;
  final String? status;

  Answer({
    required this.id,
    required this.questionId,
    required this.playerId,
    required this.answerText,
    required this.submittedAt,
    this.isCorrect,
    this.roomPin,
    this.playerName,
    this.status,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String?;

    return Answer(
      id: json['id'] as String,
      questionId: json['questionId'] as String,
      playerId: json['playerId'] as String,
      answerText: json['answer']?.toString() ?? '',
      submittedAt: DateTime.tryParse(
        json['submittedAt']?.toString() ?? '',
      ) ?? DateTime.now(),
      isCorrect: status == 'correct'
          ? true
          : status == 'wrong'
          ? false
          : null,
      roomPin: json['pin']?.toString(),
      playerName: json['name'] as String?,
      status: status,
    );
  }
}