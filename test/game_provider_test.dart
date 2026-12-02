import 'package:flutter_test/flutter_test.dart';
import 'package:qkind/providers/game_provider.dart';
import 'package:qkind/models/player.dart';
import 'package:qkind/models/question.dart';
import 'package:qkind/models/answer.dart';
import 'package:qkind/models/room.dart';

void main() {
  late GameProvider gameProvider;

  setUp(() {
    gameProvider = GameProvider();

    gameProvider.addPlayer(
      Player(id: 'P1', name: 'Player 1', roomPin: '1234'),
    );

    gameProvider.addPlayer(
      Player(id: 'P2', name: 'Player 2', roomPin: '1234'),
    );
  });

  test('Pemain pertama mendapat giliran pertama', () {
    expect(gameProvider.currentPlayer?.id, 'P1');
  });

  test('Jawaban benar menambah 10 poin dan mengganti giliran', () {
    gameProvider.markCorrect('P1');

    expect(gameProvider.scores[0].points, 10);
    expect(gameProvider.currentPlayer?.id, 'P2');
  });

  test('Jawaban salah tidak menambah poin dan mengganti giliran', () {
    gameProvider.markWrong('P1');

    expect(gameProvider.scores[0].points, 0);
    expect(gameProvider.scores[0].wrongAnswers, 1);
    expect(gameProvider.currentPlayer?.id, 'P2');
  });

  test('Giliran kembali ke pemain pertama setelah pemain terakhir', () {
    gameProvider.nextPlayer();
    gameProvider.nextPlayer();

    expect(gameProvider.currentPlayer?.id, 'P1');
  });

  test('Tidak ada pemain aktif jika daftar pemain kosong', () {
    final emptyProvider = GameProvider();

    expect(emptyProvider.currentPlayer, isNull);
  });

  test('Reset game menghapus pemain dan mengembalikan giliran', () {
    gameProvider.nextPlayer();
    gameProvider.resetGame();

    expect(gameProvider.players, isEmpty);
    expect(gameProvider.scores, isEmpty);
    expect(gameProvider.currentPlayer, isNull);
    expect(gameProvider.currentPlayerIndex, 0);
  });
  test('Pemain yang tidak terdaftar tidak mendapat skor', () {
    gameProvider.markCorrect('P99');

    expect(gameProvider.scores[0].points, 0);
    expect(gameProvider.scores[1].points, 0);
    expect(gameProvider.currentPlayer?.id, 'P1');
  });

  test('Pemain yang sama tidak bisa ditambahkan dua kali', () {
    gameProvider.addPlayer(
      Player(id: 'P1', name: 'Player 1 Again', roomPin: '1234'),
    );

    expect(gameProvider.players.length, 2);
    expect(gameProvider.scores.length, 2);
  });

  test('Soal dari room yang berbeda tidak bisa ditambahkan', () {
    final question = Question(
      id: 'Q1',
      roomPin: '9999',
      questionText: 'What is Flutter?',
      type: 'multiple choice',
      correctAnswer: 'Framework',
    );

    gameProvider.addQuestion(question);

    expect(gameProvider.questions, isEmpty);
  });

  test('Jawaban untuk soal yang bukan soal aktif ditolak', () {
    final answer = Answer(
      id: 'A1',
      questionId: 'Q99',
      playerId: 'P1',
      answerText: 'Framework',
      submittedAt: DateTime.now(),
    );

    gameProvider.submitAnswer(answer);

    expect(gameProvider.answers, isEmpty);
  });

  test('Pemain tidak bisa mengirim jawaban dua kali untuk soal yang sama', () {
    gameProvider.createRoom(
      Room(pin: '1234', roomName: 'Room 1', teacherId: 'T1'),
    );

    gameProvider.addPlayer(
      Player(id: 'P1', name: 'Player 1', roomPin: '1234'),
    );

    final question = Question(
      id: 'Q1',
      roomPin: '1234',
      questionText: 'What is Flutter?',
      type: 'multiple choice',
      correctAnswer: 'Framework',
    );

    gameProvider.addQuestion(question);
    gameProvider.setActiveQuestion(question);

    final answer1 = Answer(
      id: 'A1',
      questionId: 'Q1',
      playerId: 'P1',
      answerText: 'Framework',
      submittedAt: DateTime.now(),
    );

    final answer2 = Answer(
      id: 'A2',
      questionId: 'Q1',
      playerId: 'P1',
      answerText: 'Library',
      submittedAt: DateTime.now(),
    );

    gameProvider.submitAnswer(answer1);
    gameProvider.submitAnswer(answer2);

    expect(gameProvider.answers.length, 1);
  });
}
