
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  static const Color bunny = Color(0xFFFFE7FF);
  static const Color green = Color(0xFFB2F9E7);
  static const Color lemon = Color(0xFFFFFABF);
  static const Color lilac = Color(0xFFBFC4FF);
  static const Color pink = Color(0xFFF4ADCF);
  static const Color dark = Color(0xFF454052);

  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadLeaderboard();
  }

  Future<void> loadLeaderboard() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await context.read<GameProvider>().refreshLeaderboardOnline();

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

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    final sortedScores = [...game.scores]
      ..sort((a, b) => b.points.compareTo(a.points));

    return Scaffold(
      backgroundColor: bunny,
      appBar: AppBar(
        title: const Text(
          'Leaderboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: bunny,
        foregroundColor: dark,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadLeaderboard,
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
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: lemon,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.emoji_events_rounded,
                          size: 60,
                          color: dark,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Classroom Champions',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'See who leads the classroom quiz!',
                          style: TextStyle(color: dark),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _summaryCard(
                          icon: Icons.groups_rounded,
                          title: 'Students',
                          value: '${game.players.length}',
                          color: green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _summaryCard(
                          icon: Icons.emoji_events_rounded,
                          title: 'Ranked',
                          value: '${sortedScores.length}',
                          color: lilac,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Top Players',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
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
                                      onPressed: loadLeaderboard,
                                      child: const Text('Try Again'),
                                    ),
                                  ],
                                ),
                              )
                            : sortedScores.isEmpty
                                ? const Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.leaderboard_rounded,
                                          size: 55,
                                          color: dark,
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          'No leaderboard data yet.',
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
                                    itemCount: sortedScores.length,
                                    itemBuilder: (context, index) {
                                      final score = sortedScores[index];

                                      final player = game.players
                                          .where(
                                            (p) =>
                                                p.id == score.playerId,
                                          )
                                          .firstOrNull;

                                      final colors = [
                                        lemon,
                                        lilac,
                                        pink,
                                        green,
                                      ];

                                      return Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        padding: const EdgeInsets.all(17),
                                        decoration: BoxDecoration(
                                          color: colors[
                                              index % colors.length],
                                          borderRadius:
                                              BorderRadius.circular(18),
                                        ),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: Colors.white,
                                              child: Text(
                                                '${index + 1}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: dark,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 13),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    player?.name ??
                                                        score.playerId,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: dark,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Correct: ${score.correctAnswers}  |  Wrong: ${score.wrongAnswers}',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: dark,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              children: [
                                                Text(
                                                  '${score.points}',
                                                  style: const TextStyle(
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.bold,
                                                    color: dark,
                                                  ),
                                                ),
                                                const Text(
                                                  'Points',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: dark,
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
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : loadLeaderboard,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Refresh Leaderboard'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: lilac,
                        foregroundColor: dark,
                        elevation: 0,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back to Dashboard'),
                    style: TextButton.styleFrom(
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

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: dark),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          Text(
            title,
            style: const TextStyle(color: dark),
          ),
        ],
      ),
    );
  }
}