class Score {
  final String playerId;
  final String roomPin;
  final int points;
  final int correctAnswers;
  final int wrongAnswers;

  final int? rank;
  final String? playerName;

  Score({
    required this.playerId,
    required this.roomPin,
    this.points = 0,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.rank,
    this.playerName,
  });

  factory Score.fromJson(
      Map<String, dynamic> json, {
        required String roomPin,
      }) {
    return Score(
      playerId: json['playerId'] as String,
      roomPin: roomPin,
      points: (json['points'] as num?)?.toInt() ?? 0,
      correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
      wrongAnswers: (json['wrongAnswers'] as num?)?.toInt() ?? 0,
      rank: (json['rank'] as num?)?.toInt(),
      playerName: json['name'] as String?,
    );
  }
}