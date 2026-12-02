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
}
