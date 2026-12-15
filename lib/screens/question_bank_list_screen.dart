
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import 'question_bank_screen.dart';

class QuestionBankListScreen extends StatefulWidget {
  const QuestionBankListScreen({super.key});

  @override
  State<QuestionBankListScreen> createState() =>
      _QuestionBankListScreenState();
}

class _QuestionBankListScreenState
    extends State<QuestionBankListScreen> {
  bool isLoading = true;
  String? errorMessage;

  static const Color backgroundColor = Color(0xFFFFE7FF);
  static const Color darkColor = Color(0xFF454052);
  static const Color yellowColor = Color(0xFFFFFABF);
  static const Color greenColor = Color(0xFFB2F9E7);
  static const Color lilacColor = Color(0xFFBFC4FF);

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  Future<void> loadQuestions() async {
    try {
      await context.read<GameProvider>().loadQuestionsOnline();

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> openCreateQuestion() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const QuestionBankScreen(),
      ),
    );

    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    await loadQuestions();
  }

  String getTypeName(String type) {
    switch (type.toLowerCase()) {
      case 'mcq':
      case 'multiple_choice':
        return 'Multiple Choice';
      case 'true_false':
        return 'True / False';
      case 'essay':
      case 'short_answer':
        return 'Short Answer';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkColor,
        elevation: 0,
        title: const Text(
          'Question Bank',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<GameProvider>(
        builder: (context, game, child) {
          if (isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 50,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Failed to load questions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          isLoading = true;
                        });
                        loadQuestions();
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final questions = game.questions;

          return RefreshIndicator(
            onRefresh: loadQuestions,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My Questions',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: darkColor,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Manage your saved questions',
                            style: TextStyle(color: darkColor),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: yellowColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${questions.length} Questions',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: darkColor,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: openCreateQuestion,
                    icon: const Icon(Icons.add),
                    label: const Text('Add New Question'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: greenColor,
                      foregroundColor: darkColor,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                if (questions.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.library_books_outlined,
                          size: 55,
                          color: darkColor,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No questions yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Start by adding your first question.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: darkColor),
                        ),
                      ],
                    ),
                  ),

                ...questions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final question = entry.value;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: lilacColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                question.topic?.isNotEmpty == true
                                    ? question.topic!
                                    : 'General',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: darkColor,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '#${index + 1}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 13),

                        Text(
                          question.questionText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          getTypeName(question.type),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),

                        if (question.options.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ...question.options.asMap().entries.map((option) {
                            final isCorrect =
                                option.key == question.correctIndex;

                            return Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 7),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isCorrect
                                    ? greenColor.withValues(alpha: 0.5)
                                    : const Color(0xFFF7F7F7),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      option.value,
                                      style: const TextStyle(
                                        color: darkColor,
                                      ),
                                    ),
                                  ),
                                  if (isCorrect)
                                    const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 18,
                                    ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}