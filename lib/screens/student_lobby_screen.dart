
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

class _StudentLobbyScreenState extends State<StudentLobbyScreen> {
  Timer? roomTimer;

  bool isChecking = false;
  bool isNavigating = false;

  String statusMessage = 'Menunggu guru memulai permainan...';

  @override
  void initState() {
    super.initState();

    // Langsung periksa room ketika halaman dibuka.
    checkRoom();

    // Periksa kondisi room setiap 3 detik.
    roomTimer = Timer.periodic(
      const Duration(seconds: 3),
      (timer) {
        checkRoom();
      },
    );
  }

  // Memeriksa kondisi room dan soal aktif.
  Future<void> checkRoom() async {
    if (isChecking || isNavigating) return;

    isChecking = true;

    try {
      final provider = context.read<GameProvider>();

      // Ambil kondisi room dari backend.
      final roomData = await provider.watchRoom(widget.pin);

      if (!mounted || isNavigating) return;

      // Periksa apakah permainan sudah selesai.
      if (roomData['status'] == 'finished') {
        roomTimer?.cancel();

        setState(() {
          statusMessage = 'Permainan telah selesai.';
        });

        return;
      }

      final activeQuestion = roomData['activeQuestion'];

      // Jika belum ada soal, tetap menunggu.
      if (activeQuestion == null) {
        if (statusMessage !=
            'Menunggu guru memulai permainan...') {
          setState(() {
            statusMessage =
                'Menunggu guru memulai permainan...';
          });
        }
        return;
      }

      // Guru sudah menampilkan soal.
      if (mounted) {
        setState(() {
          statusMessage = 'Guru sudah memulai permainan!';
        });
      }

      // Ambil detail soal aktif dari backend.
      final questionData =
          await provider.getActiveQuestion(widget.pin);

      if (!mounted || isNavigating) return;

      final question = questionData['question'];

      // Jika soal belum tersedia, coba lagi pada polling berikutnya.
      if (question == null) {
        setState(() {
          statusMessage = 'Menunggu soal tersedia...';
        });
        return;
      }

      // Pastikan data soal berbentuk Map.
      final questionMap =
          Map<String, dynamic>.from(question as Map);

      // Ambil nomor ronde dari backend.
      final roundValue = questionData['round'];

      if (roundValue is! num) {
        setState(() {
          statusMessage = 'Menunggu data soal yang valid...';
        });
        return;
      }

      // Hentikan polling sebelum berpindah halaman.
      isNavigating = true;
      roomTimer?.cancel();

      debugPrint('Soal pertama berhasil ditemukan.');
      debugPrint('Room PIN: ${widget.pin}');
      debugPrint('Round: $roundValue');

      // Pindah ke Answer Screen.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AnswerScreen(
            pin: widget.pin,
            questionData: questionMap,
            initialRound: roundValue.toInt(),
          ),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Student Lobby Error: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      // Jika gagal, polling berikutnya tetap bisa mencoba.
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
                textAlign: TextAlign.center,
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
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
