import 'package:flutter/material.dart';
import 'join_screen.dart';
import 'teacher_dashboard_screen.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const lemon = Color(0xFFFFFABF);
    const bunny = Color(0xFFFFE7FF);
    const green = Color(0xFFB2F9E7);
    const pink = Color(0xFFF4ADCF);
    const lilac = Color(0xFFBFC4FF);
    const dark = Color(0xFF454052);
    const grey = Color(0xFF777383);

    return Scaffold(
      backgroundColor: bunny,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // App Logo
                    Container(
                      width: 85,
                      height: 85,
                      decoration: BoxDecoration(
                        color: lilac,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        size: 48,
                        color: dark,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // App Name
                    const Text(
                      'QKind',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'FUN AND INTERACTIVE LEARNING TOGETHER!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        color: grey,
                      ),
                    ),

                    const SizedBox(height: 45),

                    const Text(
                      'Welcome to QKind!',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Make classroom learning more fun and interactive.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: grey,
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Teacher Card
                    _buildRoleCard(
                      context: context,
                      title: 'Teacher',
                      description:
                          'Create a quiz room, manage questions, '
                          'and evaluate student answers.',
                      icon: Icons.cast_for_education_rounded,
                      color: dark,
                      backgroundColor: green,
                      buttonColor: const Color(0xFF72CDB5),
                      buttonText: 'Continue as Teacher',
                    ),

                    const SizedBox(height: 20),

                    // Student Card
                    _buildRoleCard(
                      context: context,
                      title: 'Student',
                      description:
                          'Join a classroom quiz using your name '
                          'and room PIN.',
                      icon: Icons.groups_rounded,
                      color: dark,
                      backgroundColor: pink,
                      buttonColor: const Color(0xFFD982AE),
                      buttonText: 'Continue as Student',
                    ),

                    const SizedBox(height: 35),

                    const Text(
                      'Learn • Play • Grow Together',
                      style: TextStyle(
                        fontSize: 12,
                        color: grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Reusable Role Card
  Widget _buildRoleCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required Color buttonColor,
    required String buttonText,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: color,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                if (title == 'Student') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const JoinScreen(),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TeacherDashboardScreen(),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: const Color(0xFF454052),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}