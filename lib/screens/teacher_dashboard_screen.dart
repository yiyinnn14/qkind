import 'package:flutter/material.dart';

import 'create_room_screen.dart';
import 'question_bank_screen.dart';
import 'host_quiz_screen.dart';
import 'evaluation_screen.dart';
import 'leaderboard_screen.dart';
import 'question_bank_list_screen.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  static const Color backgroundColor = Color(0xFFFFE7FF);
  static const Color darkColor = Color(0xFF454052);
  static const Color greenColor = Color(0xFFB2F9E7);
  static const Color pinkColor = Color(0xFFF4ADCF);
  static const Color lilacColor = Color(0xFFBFC4FF);
  static const Color yellowColor = Color(0xFFFFFABF);

  void openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: const Text(
          'Teacher Dashboard',
          style: TextStyle(
            color: darkColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: darkColor),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hello, Teacher!',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'What would you like to do today?',
                    style: TextStyle(
                      fontSize: 15,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 25),

                  DashboardCard(
                    title: 'Create Room',
                    description: 'Create a room and invite students',
                    icon: Icons.add_home_rounded,
                    color: greenColor,
                    onTap: () => openPage(
                      context,
                      const CreateRoomScreen(),
                    ),
                  ),

                  DashboardCard(
                    title: 'Question Bank',
                    description: 'Create and manage your questions',
                    icon: Icons.library_books_rounded,
                    color: yellowColor,
                    onTap: () => openPage(
                      context,
                      const QuestionBankListScreen(),
                    ),
                  ),

                  DashboardCard(
                    title: 'Host Quiz',
                    description: 'Display questions for your students',
                    icon: Icons.cast_for_education_rounded,
                    color: lilacColor,
                    onTap: () => openPage(
                      context,
                      const HostQuizScreen(),
                    ),
                  ),

                  DashboardCard(
                    title: 'Evaluation',
                    description: 'Review and grade student answers',
                    icon: Icons.fact_check_rounded,
                    color: pinkColor,
                    onTap: () => openPage(
                      context,
                      const EvaluationScreen(),
                    ),
                  ),

                  DashboardCard(
                    title: 'Leaderboard',
                    description: 'View student rankings and scores',
                    icon: Icons.emoji_events_rounded,
                    color: yellowColor,
                    onTap: () => openPage(
                      context,
                      const LeaderboardScreen(),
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

class DashboardCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    size: 29,
                    color: const Color(0xFF454052),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF454052),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF454052),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 17,
                  color: Color(0xFF454052),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}