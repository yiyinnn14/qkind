
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';

class AnswerScreen extends StatefulWidget {
  final String pin;
  final Map<String, dynamic> questionData;

  const AnswerScreen({
    super.key,
    required this.pin,
    required this.questionData,
  });

  @override
  State<AnswerScreen> createState() => _AnswerScreenState();
}

class _AnswerScreenState extends State<AnswerScreen> {
  final TextEditingController answerController =
      TextEditingController();

  int? selectedAnswer;

  bool isLoading = false;
  bool isSubmitted = false;

  @override
  void dispose() {
    answerController.dispose();
    super.dispose();
  }

  // Mengirim jawaban siswa ke backend
  Future<void> submitAnswer() async {
    if (isLoading || isSubmitted) return;

    final questionId =
        widget.questionData['id']?.toString() ??
        widget.questionData['questionId']?.toString();

    if (questionId == null || questionId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID soal tidak ditemukan!'),
        ),
      );
      return;
    }

    final List options =
        widget.questionData['options'] is List
            ? widget.questionData['options'] as List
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

    // Jawaban pilihan ganda dikirim sebagai index angka
    final dynamic answer = isMultipleChoice
        ? selectedAnswer
        : answerController.text.trim();

    setState(() {
      isLoading = true;
    });

    try {
      await context.read<GameProvider>().sendAnswer(
        questionId,
        answer,
      );

      if (!mounted) return;

      setState(() {
        isSubmitted = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jawaban berhasil dikirim!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim jawaban: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questionData;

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
              style: const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Question:',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              questionText,
              style: const TextStyle(
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 24),

            // Pilihan ganda
            if (options.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    return RadioListTile<int>(
                      title: Text(
                        options[index].toString(),
                      ),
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

            // Jawaban berupa teks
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

            // Tombol submit
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading || isSubmitted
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