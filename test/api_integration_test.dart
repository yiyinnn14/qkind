import 'package:flutter_test/flutter_test.dart';
import 'package:qkind/providers/game_provider.dart';
import 'package:qkind/services/api_service.dart';

void main() {
  final api = ApiService.instance;
  late GameProvider provider;
  late String originalBaseUrl;

  setUp(() {
    originalBaseUrl = api.baseUrl;
    api.baseUrl = 'http://localhost:4000';
    api.logout();
    provider = GameProvider();
  });

  tearDown(() {
    provider.dispose();
    api.logout();
    api.baseUrl = originalBaseUrl;
  });

  test('Full Integration Test QKind', () async {
    final email =
        'guru${DateTime.now().microsecondsSinceEpoch}@test.com';

    // 1. Registrasi guru
    await api.registerTeacher(
      name: 'Guru Test',
      email: email,
      password: 'rahasia123',
    );

    final teacherToken = api.sessionToken;
    expect(teacherToken, isNotNull);

    // 2. Guru membuat room
    await provider.createRoomOnline();

    expect(provider.activeRoom, isNotNull);

    final pin = provider.activeRoom!.pin;
    expect(pin, isNotEmpty);

    // 3. Mengambil topik
    await provider.loadTopicsOnline();
    expect(provider.topics, contains('Digital Safety'));

    // 4. Mengambil bank soal
    await provider.loadQuestionsOnline();
    expect(provider.questions, isNotEmpty);

    // 5. Membuat soal custom
    final customText = 'Soal test $email';

    await provider.createQuestionOnline(
      topic: 'Digital Safety',
      type: 'essay',
      text: customText,
    );

    expect(
      provider.questions.any(
            (question) => question.questionText == customText,
      ),
      isTrue,
    );

    // 6. Siswa bergabung
    api.logout();

    await provider.joinRoomOnline(
      pin: pin,
      name: 'Budi',
    );

    final studentToken = api.sessionToken;

    expect(studentToken, isNotNull);
    expect(provider.onlinePlayer?.name, 'Budi');

    await provider.refreshRoomOnline();

    expect(
      provider.players.any((player) => player.name == 'Budi'),
      isTrue,
    );

    // 7. Guru menampilkan soal pilihan ganda
    api.restoreSession(teacherToken);

    await provider.showQuestionOnline(
      questionId: 'q1',
    );

    expect(provider.activeQuestion?.id, 'q1');
    expect(provider.activeQuestion?.type, 'mcq');

    // 8. Siswa menerima soal
    api.restoreSession(studentToken);

    await provider.refreshRoomOnline();

    expect(provider.activeQuestion?.id, 'q1');
    expect(provider.activeQuestion?.correctIndex, isNull);

    // 9. Siswa menjawab pilihan ganda
    final mcqAnswer = await provider.submitAnswerOnline(
      questionId: 'q1',
      answer: 2,
    );

    expect(mcqAnswer.status, 'correct');
    expect(mcqAnswer.isCorrect, isTrue);

    // 10. Guru menampilkan soal essay
    api.restoreSession(teacherToken);

    await provider.showQuestionOnline(
      questionId: 'q5',
    );

    expect(provider.activeQuestion?.type, 'essay');

    // 11. Siswa mengirim jawaban essay
    api.restoreSession(studentToken);

    await provider.refreshRoomOnline();

    final essayAnswer = await provider.submitAnswerOnline(
      questionId: 'q5',
      answer: 'Karena akun lain juga berisiko diretas.',
    );

    expect(essayAnswer.status, 'pending');
    expect(essayAnswer.isCorrect, isNull);

    // 12. Guru mengambil jawaban siswa
    api.restoreSession(teacherToken);

    await provider.loadAnswersOnline();

    expect(
      provider.answers.any(
            (answer) => answer.id == essayAnswer.id,
      ),
      isTrue,
    );

    // 13. Guru menilai jawaban essay
    await provider.gradeAnswerOnline(
      answerId: essayAnswer.id,
      correct: true,
    );

    final gradedAnswer = provider.answers.firstWhere(
          (answer) => answer.id == essayAnswer.id,
    );

    expect(gradedAnswer.status, 'correct');

    // 14. Memeriksa leaderboard
    await provider.refreshLeaderboardOnline();

    final studentScore = provider.scores.firstWhere(
          (score) => score.playerId == provider.onlinePlayer!.id,
    );

    expect(studentScore.points, 20);
    expect(studentScore.rank, 1);

    // 15. Guru mengakhiri permainan
    await provider.endRoomOnline();

    expect(provider.activeRoom?.status, 'finished');
  });

  test('Integrasi pengambilan topik soal', () async {
    await provider.loadTopicsOnline();

    expect(
      provider.topics,
      containsAll([
        'Digital Safety',
        'Privacy',
        'Cyberbullying',
        'Hoax',
      ]),
    );
  });
}