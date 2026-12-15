
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';

class EvaluationScreen extends StatefulWidget {
  const EvaluationScreen({super.key});

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  static const Color bunny = Color(0xFFFFE7FF);
  static const Color green = Color(0xFFB2F9E7);
  static const Color lilac = Color(0xFFBFC4FF);
  static const Color pink = Color(0xFFF4ADCF);
  static const Color dark = Color(0xFF454052);

  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadAnswers();
  }

  Future<void> loadAnswers() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await context.read<GameProvider>().loadAnswersOnline();

      if (!mounted) return;
      setState(() => isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> gradeAnswer(String answerId, bool correct) async {
    try {
      await context.read<GameProvider>().gradeAnswerOnline(
            answerId: answerId,
            correct: correct,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            correct ? 'Answer marked as correct!' : 'Answer marked as incorrect!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to grade answer: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final answers = game.answers;

    return Scaffold(
      backgroundColor: bunny,
      appBar: AppBar(
        title: const Text(
          'Evaluation',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: bunny,
        foregroundColor: dark,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadAnswers,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: lilac,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.fact_check_rounded,
                          size: 45,
                          color: dark,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Student Answer Evaluation',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Review student answers and give scores.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: dark),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Submitted Answers (${answers.length})',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: isLoading
                        ? const Center(
                            child: CircularProgressIndicator(color: dark),
                          )
                        : errorMessage != null
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: dark),
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton(
                                      onPressed: loadAnswers,
                                      child: const Text('Try Again'),
                                    ),
                                  ],
                                ),
                              )
                            : answers.isEmpty
                                ? const Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.inbox_rounded,
                                          size: 55,
                                          color: dark,
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          'No answers submitted yet.',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: dark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: answers.length,
                                    itemBuilder: (context, index) {
                                      final answer = answers[index];
                                      final isGraded = answer.isCorrect != null;

                                      return Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 14),
                                        padding: const EdgeInsets.all(18),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const CircleAvatar(
                                                  backgroundColor: pink,
                                                  child: Icon(
                                                    Icons.person,
                                                    color: dark,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Text(
                                                    answer.playerName ??
                                                        answer.playerId,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                      color: dark,
                                                    ),
                                                  ),
                                                ),
                                                if (isGraded)
                                                  Text(
                                                    answer.isCorrect!
                                                        ? 'Correct'
                                                        : 'Wrong',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: answer.isCorrect!
                                                          ? Colors.green
                                                          : Colors.red,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 15),
                                            const Text(
                                              'Student Answer:',
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              answer.answerText,
                                              style: const TextStyle(
                                                fontSize: 17,
                                                color: dark,
                                              ),
                                            ),
                                            const SizedBox(height: 15),
                                            if (!isGraded)
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: ElevatedButton.icon(
                                                      onPressed: () =>
                                                          gradeAnswer(
                                                        answer.id,
                                                        true,
                                                      ),
                                                      icon: const Icon(
                                                        Icons.check,
                                                      ),
                                                      label:
                                                          const Text('Correct'),
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor: green,
                                                        foregroundColor: dark,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: ElevatedButton.icon(
                                                      onPressed: () =>
                                                          gradeAnswer(
                                                        answer.id,
                                                        false,
                                                      ),
                                                      icon: const Icon(
                                                        Icons.close,
                                                      ),
                                                      label:
                                                          const Text('Incorrect'),
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor: pink,
                                                        foregroundColor: dark,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Back to Dashboard'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: dark,
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}