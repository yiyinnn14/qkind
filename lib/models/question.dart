class Question {
  final String id;
  final String roomPin;
  final String questionText;
  final String type;
  final List<String> options;
  final String correctAnswer;

  final String? topic;
  final String? imageUrl;
  final int? correctIndex;

  Question({
    required this.id,
    required this.roomPin,
    required this.questionText,
    required this.type,
    this.options = const [],
    required this.correctAnswer,
    this.topic,
    this.imageUrl,
    this.correctIndex,
  });

  factory Question.fromJson(
      Map<String, dynamic> json, {
        required String roomPin,
      }) {
    final options = List<String>.from(json['options'] ?? []);
    final correctIndex = (json['correctIndex'] as num?)?.toInt();

    return Question(
      id: json['id'] as String,
      roomPin: roomPin,
      questionText: json['text'] as String,
      type: json['type'] as String,
      options: options,
      topic: json['topic'] as String?,
      imageUrl: json['imageUrl'] as String?,
      correctIndex: correctIndex,
      correctAnswer: correctIndex != null &&
          correctIndex >= 0 &&
          correctIndex < options.length
          ? options[correctIndex]
          : '',
    );
  }
}