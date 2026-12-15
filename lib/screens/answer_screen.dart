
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

    // Memeriksa perubahan soal setiap 2 detik.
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

      final roomData = await provider.watchRoom(widget.pin);

      if (!mounted) return;

      // Memeriksa apakah permainan sudah selesai.
      if (roomData['status'] == 'finished') {
        setState(() {
          isGameFinished = true;
        });

        questionTimer?.cancel();
        return;
      }

      // Mengambil nomor ronde terbaru.
      final newRound =
          (roomData['round'] as num).toInt();

      final roomQuestion = roomData['activeQuestion'];

      final roomQuestionId = roomQuestion is Map
          ? (roomQuestion['id'] ??
                  roomQuestion['questionId'])
              ?.toString()
          : null;

      // Memeriksa apakah ronde atau ID soal berubah.
      final bool isNewQuestion =
          newRound > currentRound ||
          (roomQuestionId != null &&
              roomQuestionId != currentQuestionId);

      if (!isNewQuestion) return;

      final response =
          await provider.getActiveQuestion(widget.pin);

      if (!mounted || isGameFinished) return;

      final responseRound =
          (response['round'] as num).toInt();

      final newQuestion = response['question'];

      if (newQuestion == null) return;

      final updatedQuestion =
          Map<String, dynamic>.from(newQuestion);

      final updatedQuestionId =
          updatedQuestion['id']?.toString() ??
          updatedQuestion['questionId']?.toString();

      // Pastikan soal benar-benar berbeda atau ronde berubah.
      if (responseRound <= currentRound &&
          updatedQuestionId == currentQuestionId) {
        return;
      }

      setState(() {
        currentQuestion = updatedQuestion;

        currentRound = responseRound;
        currentQuestionId = updatedQuestionId;

        questionVersion++;

        // Reset jawaban sebelumnya.
        selectedAnswer = null;
        answerController.clear();

        isSubmitted = false;
        isLoading = false;
      });
    } catch (e) {
      // Polling akan mencoba kembali pada pemeriksaan berikutnya.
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

      // Hanya memperbarui status jika soal belum berubah.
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
                      onChanged: isSubmitted || isLoading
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
                enabled: !isSubmitted && !isLoading,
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
