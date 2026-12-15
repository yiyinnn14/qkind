import 'package:flutter/material.dart';

import '../models/room.dart';
import '../models/player.dart';
import '../models/question.dart';
import '../models/answer.dart';
import '../models/score.dart';
import '../services/api_service.dart';

class GameProvider extends ChangeNotifier {
  final ApiService _api = ApiService.instance;

  Room? activeRoom;
  Question? activeQuestion;

  List<Player> players = [];
  List<Question> questions = [];
  List<Answer> answers = [];
  List<Score> scores = [];
  List<String> topics = [];

  Player? onlinePlayer;

  int currentPlayerIndex = 0;

  void createRoom(Room room) {
    activeRoom = room;
    players = [];
    questions = [];
    answers = [];
    scores = [];
    activeQuestion = null;
    onlinePlayer = null;
    currentPlayerIndex = 0;

    notifyListeners();
  }

  void addPlayer(Player player) {
    if (players.any((existingPlayer) => existingPlayer.id == player.id)) {
      return;
    }

    players.add(player);

    scores.add(Score(playerId: player.id, roomPin: player.roomPin));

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

    if (!players.any((player) => player.id == answer.playerId)) {
      return;
    }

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
    final index = scores.indexWhere((score) => score.playerId == playerId);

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
    final index = scores.indexWhere((score) => score.playerId == playerId);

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
    activeQuestion = null;
    onlinePlayer = null;
    players = [];
    questions = [];
    answers = [];
    scores = [];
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

  Future<void> createRoomOnline() async {
    if (!ApiService.instance.isLoggedIn) {
    try {
      await ApiService.instance.registerTeacher(
        name: 'Teacher QKind',
        email: 'teacher@qkind.com',
        password: 'password123',
      );
    } catch (_) {
      await ApiService.instance.loginTeacher(
        email: 'teacher@qkind.com',
        password: 'password123',
      );
    }
  }

  final response = await _api.createRoom();
  createRoom(Room.fromJson(response));
}

  Future<void> joinRoomOnline({
    required String pin,
    required String name,
  }) async {
    final response = await _api.joinRoom(pin: pin, name: name);

    createRoom(
      Room.fromJson(Map<String, dynamic>.from(response['room'] as Map)),
    );

    onlinePlayer = Player.fromJson(
      Map<String, dynamic>.from(response['player'] as Map),
      roomPin: pin,
    );

    await refreshRoomOnline();
  }

  Future<void> refreshRoomOnline() async {
    final pin = activeRoom?.pin;

    if (pin == null) return;

    final response = await _api.getRoom(pin);

    if (activeRoom?.pin != pin) return;

    final room = Room.fromJson(response);

    activeRoom = room;
    activeQuestion = room.activeQuestion;

    players = (response['players'] as List? ?? [])
        .map(
          (player) => Player.fromJson(
            Map<String, dynamic>.from(player as Map),
            roomPin: pin,
          ),
        )
        .toList();

    if (currentPlayerIndex >= players.length) {
      currentPlayerIndex = 0;
    }

    notifyListeners();
  }

  Future<void> loadTopicsOnline() async {
    final response = await _api.getTopics();

    topics = response.map((topic) => topic.toString()).toList();

    notifyListeners();
  }

  Future<void> loadQuestionsOnline({String? topic, String? type}) async {
    final pin = activeRoom?.pin ?? '';

    final response = await _api.getQuestions(topic: topic, type: type);

    questions = response
        .map(
          (question) => Question.fromJson(
            Map<String, dynamic>.from(question as Map),
            roomPin: pin,
          ),
        )
        .toList();

    notifyListeners();
  }

  
Future<void> createQuestionOnline({
  required String topic,
  required String type,
  required String text,
  List<String>? options,
  int? correctIndex,
  String? imageUrl,
}) async {
  // Pastikan guru sudah login sebelum menyimpan soal.
  if (!ApiService.instance.isLoggedIn) {
    try {
      await ApiService.instance.registerTeacher(
        name: 'Teacher QKind',
        email: 'teacher@qkind.com',
        password: 'password123',
      );
    } catch (_) {
      await ApiService.instance.loginTeacher(
        email: 'teacher@qkind.com',
        password: 'password123',
      );
    }
  }

  await _api.createQuestion(
    topic: topic,
    type: type,
    text: text,
    options: options,
    correctIndex: correctIndex,
    imageUrl: imageUrl,
  );

  await loadQuestionsOnline();
}


  Future<void> showQuestionOnline({String? questionId, String? topic}) async {
    final pin = activeRoom?.pin;

    if (pin == null) {
      throw StateError('Room belum tersedia.');
    }

    await _api.showQuestion(pin, questionId: questionId, topic: topic);

    await refreshRoomOnline();
  }

  Future<Answer> submitAnswerOnline({
    required String questionId,
    required Object answer,
  }) async {
    final response = await _api.submitAnswer(
      questionId: questionId,
      answer: answer,
    );

    final submittedAnswer = Answer.fromJson(response);

    final index = answers.indexWhere((item) => item.id == submittedAnswer.id);

    if (index == -1) {
      answers.add(submittedAnswer);
    } else {
      answers[index] = submittedAnswer;
    }

    notifyListeners();

    return submittedAnswer;
  }

  Future<void> loadAnswersOnline({String? questionId}) async {
    final pin = activeRoom?.pin;

    if (pin == null) return;

    final response = await _api.getAnswers(pin, questionId: questionId);

    answers = response
        .map(
          (answer) => Answer.fromJson(Map<String, dynamic>.from(answer as Map)),
        )
        .toList();

    notifyListeners();
  }

  Future<void> gradeAnswerOnline({
    required String answerId,
    required bool correct,
  }) async {
    await _api.grade(answerId: answerId, correct: correct);

    await loadAnswersOnline();

    await refreshLeaderboardOnline();
  }

  Future<void> refreshLeaderboardOnline() async {
    final pin = activeRoom?.pin;

    if (pin == null) return;

    final response = await _api.getLeaderboard(pin);

    scores = response
        .map(
          (score) => Score.fromJson(
            Map<String, dynamic>.from(score as Map),
            roomPin: pin,
          ),
        )
        .toList();

    notifyListeners();
  }

  Future<void> endRoomOnline() async {
    final pin = activeRoom?.pin;

    if (pin == null) return;

    await _api.endRoom(pin);

    await refreshRoomOnline();

    await refreshLeaderboardOnline();
  }

  // STUDENT SCREEN COMPATIBILITY

  Future<void> joinRoom(String pin, String name) async {
    await joinRoomOnline(pin: pin, name: name);
  }

  Future<Map<String, dynamic>> watchRoom(String pin) async {
    final data = await _api.getRoom(pin);
    return data;
  }

  Future<Map<String, dynamic>> getActiveQuestion(String pin) async {
    return await _api.getActiveQuestion(pin);
  }

  Future<Map<String, dynamic>> sendAnswer(
    String questionId,
    Object answer,
  ) async {
    final result = await submitAnswerOnline(
      questionId: questionId,
      answer: answer,
    );

    return {
      'id': result.id,
      'questionId': result.questionId,
      'playerId': result.playerId,
      'pin': result.roomPin,
      'answer': answer,
      'status': result.status,
      'name': result.playerName,
    };
  }
}
