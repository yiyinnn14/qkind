class Score {
  final String playerId;
  final String roomPin;
  final int points;
  final int correctAnswers;
  final int wrongAnswers;

  Score({
    required this.playerId,
    required this.roomPin,
    this.points = 0,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
  });
}
