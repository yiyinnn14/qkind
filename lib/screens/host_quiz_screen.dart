
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';

class HostQuizScreen extends StatefulWidget {
  const HostQuizScreen({super.key});

  @override
  State<HostQuizScreen> createState() => _HostQuizScreenState();
}

class _HostQuizScreenState extends State<HostQuizScreen> {
  static const Color bunny = Color(0xFFFFE7FF);
  static const Color green = Color(0xFFB2F9E7);
  static const Color lilac = Color(0xFFBFC4FF);
  static const Color dark = Color(0xFF454052);

  Timer? refreshTimer;
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => refreshRoom(),
    );
  }

  Future<void> refreshRoom() async {
    if (!mounted || isLoading) return;

    try {
      await context.read<GameProvider>().refreshRoomOnline();
    } catch (e) {
      if (mounted) {
        setState(() => errorMessage = e.toString());
      }
    }
  }

  Future<void> showQuestion() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await context.read<GameProvider>().showQuestionOnline();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question displayed!')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final question = game.activeQuestion;

    return Scaffold(
      backgroundColor: bunny,
      appBar: AppBar(
        title: const Text(
          'Host Quiz',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: bunny,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: lilac,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.cast_for_education_rounded,
                          size: 45,
                          color: dark,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Live Quiz Room',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Room PIN: ${game.activeRoom?.pin ?? "-"}',
                          style: const TextStyle(
                            fontSize: 18,
                            color: dark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${game.players.length} students joined',
                          style: const TextStyle(color: dark),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Current Question',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: question == null
                          ? const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.quiz_outlined,
                                    size: 55,
                                    color: dark,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'No active question yet.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: dark,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Press the button below to show a question.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: dark),
                                  ),
                                ],
                              ),
                            )
                          : SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (question.topic != null)
                                    Text(
                                      question.topic!,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  const SizedBox(height: 12),
                                  Text(
                                    question.questionText,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                      color: dark,
                                    ),
                                  ),
                                  if (question.imageUrl != null &&
                                      question.imageUrl!.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    Image.network(
                                      question.imageUrl!,
                                      height: 180,
                                      errorBuilder: (_, __, ___) =>
                                          const Text('Image unavailable'),
                                    ),
                                  ],
                                  const SizedBox(height: 20),
                                  ...List.generate(
                                    question.options.length,
                                    (index) {
                                      final colors = [
                                        green,
                                        lilac,
                                        const Color(0xFFF4ADCF),
                                        const Color(0xFFFFFABF),
                                      ];

                                      return Container(
                                        width: double.infinity,
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        padding: const EdgeInsets.all(18),
                                        decoration: BoxDecoration(
                                          color: colors[index % colors.length],
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: Colors.white,
                                              child: Text(
                                                String.fromCharCode(65 + index),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: dark,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 15),
                                            Expanded(
                                              child: Text(
                                                question.options[index],
                                                style: const TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w600,
                                                  color: dark,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : showQuestion,
                      icon: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        isLoading ? 'Loading...' : 'Show Next Question',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: dark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back to Dashboard'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: dark,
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