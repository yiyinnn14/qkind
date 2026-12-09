import 'package:flutter/material.dart';
import '../models/room.dart';
import '../models/player.dart';
import '../models/question.dart';
import '../models/answer.dart';
import '../models/score.dart';
import '../services/api_service.dart';

class GameProvider extends ChangeNotifier {
  final ApiService api = ApiService();

  Room? activeRoom;

  List<Player> players = [];
  List<Question> questions = [];
  List<Answer> answers = [];
  List<Score> scores = [];

  int currentPlayerIndex = 0;

  Question? activeQuestion;

Future<void> joinRoom(String pin, String name) async {
  try {
    final data = await api.joinRoom(pin, name);

    final playerData = data['player'];

    final player = Player(
      id: playerData['id'],
      name: playerData['name'],
      roomPin: pin,
    );

    addPlayer(player);

    notifyListeners();
  } catch (e) {
    throw Exception('Gagal bergabung ke room: $e');
  }
}

Future<Map<String, dynamic>> watchRoom(String pin) async {
  try {
    final data = await api.watchRoom(pin);

    notifyListeners();

    return data;
  } catch (e) {
    throw Exception('Gagal memantau room: $e');
  }
}

Future<Map<String, dynamic>> getActiveQuestion(String pin) async {
  try {
    final data = await api.getActiveQuestion(pin);

    notifyListeners();

    return data;
  } catch (e) {
    throw Exception('Gagal mengambil soal aktif: $e');
  }
}

Future<Map<String, dynamic>> sendAnswer(
  String questionId,
  dynamic answer,
) async {
  try {
    final data = await api.submitAnswer(questionId, answer);

    notifyListeners();

    return data;
  } catch (e) {
    throw Exception('Gagal mengirim jawaban: $e');
  }
}

  void createRoom(Room room) {
    activeRoom = room;
    players = [];
    questions = [];
    answers = [];
    scores = [];
    activeQuestion = null;
    currentPlayerIndex = 0;

    notifyListeners();
  }

  void addPlayer(Player player) {
    if (players.any((existingPlayer) => existingPlayer.id == player.id)) {
      return;
    }

    players.add(player);

    scores.add(
      Score(
        playerId: player.id,
        roomPin: player.roomPin,
      ),
    );
    if (players.length == 1) {
      currentPlayerIndex = 0;
    }

    notifyListeners();
  }

  void addQuestion(Question question) {
    if (activeRoom == null) return;
    if (question.roomPin != activeRoom!.pin) return;
    questions.add(question);

    notifyListeners();
  }

  void setActiveQuestion(Question question) {
    activeQuestion = question;
    notifyListeners();
  }


  void submitAnswer(Answer answer) {
    if (activeQuestion == null) return;
    if (answer.questionId != activeQuestion!.id) return;
    if (!players.any((player) => player.id == answer.playerId)) return;
    if (answers.any(
          (existingAnswer) =>
      existingAnswer.questionId == answer.questionId &&
          existingAnswer.playerId == answer.playerId,
    )) {
      return;
    }
    answers.add(answer);

    notifyListeners();
  }

  void markCorrect(String playerId) {
    final index = scores.indexWhere(
          (score) => score.playerId == playerId,
    );
    if (index == -1) return;
    final oldScore = scores[index];

    scores[index] = Score(
      playerId: oldScore.playerId,
      roomPin: oldScore.roomPin,
      points: oldScore.points + 10,
      correctAnswers: oldScore.correctAnswers + 1,
      wrongAnswers: oldScore.wrongAnswers,
    );

    notifyListeners();
    nextPlayer();
  }

  void markWrong(String playerId) {
    final index = scores.indexWhere(
          (score) => score.playerId == playerId,
    );
    if (index == -1) return;
    final oldScore = scores[index];

    scores[index] = Score(
      playerId: oldScore.playerId,
      roomPin: oldScore.roomPin,
      points: oldScore.points,
      correctAnswers: oldScore.correctAnswers,
      wrongAnswers: oldScore.wrongAnswers + 1,
    );

    notifyListeners();
    nextPlayer();
  }

  void resetGame() {
    activeRoom = null;
    players = [];
    questions = [];
    answers = [];
    scores = [];
    activeQuestion = null;
    currentPlayerIndex = 0;

    notifyListeners();
  }

  void nextPlayer() {
    if (players.isEmpty) return;
    currentPlayerIndex++;
    if (currentPlayerIndex >= players.length) {
      currentPlayerIndex = 0;
    }

    notifyListeners();
  }

  Player? get currentPlayer {
    if (players.isEmpty) return null;
    return players[currentPlayerIndex];
  }
}
