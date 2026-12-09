class Player {
  final String id;
  final String name;
  final String roomPin;
  final int score;

  Player({
    required this.id,
    required this.name,
    required this.roomPin,
    this.score = 0,
  });

  factory Player.fromJson(
      Map<String, dynamic> json, {
        required String roomPin,
      }) {
    return Player(
      id: json['id'] as String,
      name: json['name'] as String,
      roomPin: roomPin,
      score: (json['score'] as num?)?.toInt() ?? 0,
    );
  }
}