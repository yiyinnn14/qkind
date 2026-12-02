class Room {
  final String pin;
  final String roomName;
  final String teacherId;
  final List<String> playerIds;

  Room({
    required this.pin,
    required this.roomName,
    required this.teacherId,
    List<String>? playerIds,
  }) : playerIds = playerIds ?? [];
}
