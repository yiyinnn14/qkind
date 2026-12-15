
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';

class AnswerScreen extends StatefulWidget {
  final String pin;
  final Map<String, dynamic> questionData;
  final int initialRound;

  const AnswerScreen({
    super.key,
    required this.pin,
    required this.questionData,
    required this.initialRound,
  });

  @override
  State<AnswerScreen> createState() => _AnswerScreenState();
}

class _AnswerScreenState extends State<AnswerScreen> {
  Timer? questionTimer;

  Map<String, dynamic> currentQuestion = {};

  int currentRound = 0;
  int questionVersion = 0;

  String? currentQuestionId;

  int? selectedAnswer;

  bool isChecking = false;
  bool isGameFinished = false;
  bool isLoading = false;
  bool isSubmitted = false;

  final TextEditingController answerController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    currentQuestion =
        Map<String, dynamic>.from(widget.questionData);

    currentRound = widget.initialRound;

    currentQuestionId =
        currentQuestion['id']?.toString() ??
        currentQuestion['questionId']?.toString();

    debugPrint('Answer Screen dimulai.');
    debugPrint('PIN: ${widget.pin}');
    debugPrint('Ronde awal: $currentRound');

    // Periksa perubahan soal setiap 2 detik.
    questionTimer = Timer.periodic(
      const Duration(seconds: 2),
      (timer) {
        checkForUpdates();
      },
    );
  }

  @override
  void dispose() {
    questionTimer?.cancel();
    answerController.dispose();
    super.dispose();
  }

  // Memeriksa soal baru dan status permainan.
  Future<void> checkForUpdates() async {
    if (isChecking || isGameFinished) return;

    isChecking = true;

    try {
      final provider = context.read<GameProvider>();

      // 1. Periksa kondisi room.
      final roomData = await provider.watchRoom(widget.pin);

      if (!mounted) return;

      debugPrint(
        'Room status: ${roomData['status']}, '
        'round: ${roomData['round']}',
      );

      // 2. Periksa apakah permainan sudah selesai.
      if (roomData['status'] == 'finished') {
        setState(() {
          isGameFinished = true;
        });

        questionTimer?.cancel();

        debugPrint('Permainan telah selesai.');
        return;
      }

      // 3. Baca nomor ronde terbaru.
      final newRound =
          int.tryParse('${roomData['round']}') ?? currentRound;

      // 4. Jika belum ada ronde baru, hentikan pemeriksaan.
      if (newRound <= currentRound) return;

      debugPrint('Ronde baru terdeteksi: $newRound');

      // 5. Ambil soal terbaru dari backend.
      final response =
          await provider.getActiveQuestion(widget.pin);

      if (!mounted || isGameFinished) return;

      final responseRound =
          int.tryParse('${response['round']}') ?? 0;

      final newQuestion = response['question'];

      if (newQuestion == null) {
        debugPrint('Soal baru belum tersedia.');
        return;
      }

      final updatedQuestion =
          Map<String, dynamic>.from(newQuestion);

      // Pastikan respons masih berisi ronde yang lebih baru.
      if (responseRound <= currentRound) {
        debugPrint('Respons soal belum menunjukkan ronde baru.');
        return;
      }

      final updatedQuestionId =
          updatedQuestion['id']?.toString() ??
          updatedQuestion['questionId']?.toString();

      // 6. Perbarui soal dan reset jawaban siswa.
      setState(() {
        currentQuestion = updatedQuestion;

        currentRound = responseRound;
        currentQuestionId = updatedQuestionId;

        questionVersion++;

        selectedAnswer = null;
        answerController.clear();

        isSubmitted = false;
        isLoading = false;
      });

      debugPrint(
        'Soal berhasil diperbarui ke ronde $responseRound.',
      );
      debugPrint('ID soal baru: $updatedQuestionId');
    } catch (e, stackTrace) {
      // Tampilkan error agar masalah polling tidak tersembunyi.
      debugPrint('Polling error: $e');
      debugPrint('$stackTrace');
    } finally {
      isChecking = false;
    }
  }

  // Mengirim jawaban siswa.
  Future<void> submitAnswer() async {
    if (isLoading || isSubmitted || isGameFinished) return;

    final question = currentQuestion;

    final questionId =
        question['id']?.toString() ??
        question['questionId']?.toString();

    if (questionId == null || questionId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID soal tidak ditemukan!'),
        ),
      );
      return;
    }

    final List options =
        question['options'] is List
            ? question['options'] as List
            : [];

    final bool isMultipleChoice = options.isNotEmpty;

    if (isMultipleChoice && selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih jawaban terlebih dahulu!'),
        ),
      );
      return;
    }

    if (!isMultipleChoice &&
        answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi jawaban terlebih dahulu!'),
        ),
      );
      return;
    }

    final dynamic answer = isMultipleChoice
        ? selectedAnswer
        : answerController.text.trim();

    // Simpan versi soal saat jawaban dikirim.
    final submittedVersion = questionVersion;

    setState(() {
      isLoading = true;
    });

    try {
      await context.read<GameProvider>().sendAnswer(
        questionId,
        answer,
      );

      if (!mounted) return;

      // Jangan mengubah status jika soal sudah berganti.
      if (submittedVersion == questionVersion) {
        setState(() {
          isSubmitted = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jawaban berhasil dikirim!'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      if (submittedVersion == questionVersion) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim jawaban: $e'),
          ),
        );
      }
    } finally {
      if (mounted && submittedVersion == questionVersion) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilan ketika permainan selesai.
    if (isGameFinished) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Game Finished'),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 100,
                color: Colors.amber,
              ),
              const SizedBox(height: 20),
              const Text(
                'Game Finished!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'The teacher has ended the game.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              Text('Room PIN: ${widget.pin}'),
            ],
          ),
        ),
      );
    }

    final question = currentQuestion;

    final String questionText =
        question['questionText']?.toString() ??
        question['text']?.toString() ??
        question['question']?.toString() ??
        'Soal tidak ditemukan';

    final List options =
        question['options'] is List
            ? question['options'] as List
            : [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Answer Question'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Room PIN: ${widget.pin}',
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 12),

            Text(
              'Question $currentRound',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              questionText,
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 24),

            // Pilihan ganda.
            if (options.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    return RadioListTile<int>(
                      title: Text(options[index].toString()),
                      value: index,
                      groupValue: selectedAnswer,
                      onChanged: isSubmitted ||
                              isLoading ||
                              isGameFinished
                          ? null
                          : (value) {
                              setState(() {
                                selectedAnswer = value;
                              });
                            },
                    );
                  },
                ),
              )

            // Jawaban essay.
            else
              TextField(
                controller: answerController,
                enabled: !isSubmitted &&
                    !isLoading &&
                    !isGameFinished,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Your Answer',
                  border: OutlineInputBorder(),
                ),
              ),

            const SizedBox(height: 20),

            // Tombol submit.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ||
                        isSubmitted ||
                        isGameFinished
                    ? null
                    : submitAnswer,
                child: isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        isSubmitted
                            ? 'Answer Submitted'
                            : 'Submit Answer',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
