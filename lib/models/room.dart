import 'question.dart';

class Room {
  final String pin;
  final String roomName;
  final String teacherId;
  final List<String> playerIds;

  final String status;
  final int round;
  final Question? activeQuestion;

  Room({
    required this.pin,
    required this.roomName,
    required this.teacherId,
    List<String>? playerIds,
    this.status = 'lobby',
    this.round = 0,
    this.activeQuestion,
  }) : playerIds = playerIds ?? [];

  factory Room.fromJson(Map<String, dynamic> json) {
    final pin = json['pin'].toString();

    final players = json['players'] as List? ?? [];

    final question = json['activeQuestion'];

    return Room(
      pin: pin,
      roomName: json['roomName'] as String? ?? 'Room $pin',
      teacherId: json['teacherId'] as String? ?? '',
      playerIds: players
          .map((player) => player['id'].toString())
          .toList(),
      status: json['status'] as String? ?? 'lobby',
      round: (json['round'] as num?)?.toInt() ?? 0,
      activeQuestion: question is Map<String, dynamic>
          ? Question.fromJson(question, roomPin: pin)
          : null,
    );
  }
}