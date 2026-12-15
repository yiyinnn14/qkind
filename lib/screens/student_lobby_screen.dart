
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import 'answer_screen.dart';

class StudentLobbyScreen extends StatefulWidget {
  final String pin;

  const StudentLobbyScreen({
    super.key,
    required this.pin,
  });

  @override
  State<StudentLobbyScreen> createState() =>
      _StudentLobbyScreenState();
}

class _StudentLobbyScreenState
    extends State<StudentLobbyScreen> {
  Timer? roomTimer;

  bool isChecking = false;
  bool isNavigating = false;
  String statusMessage = 'Menunggu guru memulai permainan...';

  @override
  void initState() {
    super.initState();

    // Mulai memeriksa room
    checkRoom();

    // Periksa room setiap 3 detik
    roomTimer = Timer.periodic(
      const Duration(seconds: 3),
      (timer) {
        checkRoom();
      },
    );
  }

  Future<void> checkRoom() async {
    if (isChecking || isNavigating) return;

    isChecking = true;

    try {
      final provider = context.read<GameProvider>();

      // Mengambil kondisi room dari backend
      final roomData = await provider.watchRoom(widget.pin);

      if (!mounted || isNavigating) return;

      final activeQuestion = roomData['activeQuestion'];

      // Jika guru sudah memulai soal
      if (activeQuestion != null) {
        isNavigating = true;
        roomTimer?.cancel();

        setState(() {
          statusMessage = 'Guru sudah memulai permainan!';
        });

        // Mengambil soal aktif
        final questionData =
            await provider.getActiveQuestion(widget.pin);

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AnswerScreen(
              pin: widget.pin,
              questionData: questionData['question'],
              initialRound: (questionData['round'] as num).toInt(),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        statusMessage = 'Menghubungkan ke room...';
      });
    } finally {
      isChecking = false;
    }
  }

  @override
  void dispose() {
    roomTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Lobby'),
        centerTitle: true,
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.meeting_room,
                size: 80,
                color: Colors.blue,
              ),

              const SizedBox(height: 20),

              const Text(
                'You have joined the room!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Room PIN: ${widget.pin}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 30),

              const CircularProgressIndicator(),

              const SizedBox(height: 20),

              Text(
                statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
