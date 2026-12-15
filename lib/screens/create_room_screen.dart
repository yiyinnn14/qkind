import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  bool isLoading = false;
  String? errorMessage;
  Timer? refreshTimer;

  static const Color bunny = Color(0xFFFFE7FF);
  static const Color green = Color(0xFFB2F9E7);
  static const Color lemon = Color(0xFFFFFABF);
  static const Color lilac = Color(0xFFBFC4FF);
  static const Color pink = Color(0xFFF4ADCF);
  static const Color dark = Color(0xFF454052);

  @override
  void initState() {
    super.initState();
    createRoom();
  }

  Future<void> createRoom() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await context.read<GameProvider>().createRoomOnline();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      refreshTimer?.cancel();
      refreshTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => refreshPlayers(),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> refreshPlayers() async {
    try {
      await context.read<GameProvider>().refreshRoomOnline();
    } catch (_) {
      // Will try again on the next refresh.
    }
  }

  Future<void> copyPin(String pin) async {
    await Clipboard.setData(ClipboardData(text: pin));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Room PIN copied!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final room = game.activeRoom;
    final players = game.players;

    return Scaffold(
      backgroundColor: bunny,
      appBar: AppBar(
        title: const Text(
          'Create Room',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: bunny,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.cast_for_education_rounded,
                      size: 65,
                      color: dark,
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Your Classroom is Ready!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                    const SizedBox(height: 8),

                    const Text(
                      'Share the room PIN with your students.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: dark),
                    ),
                    const SizedBox(height: 30),

                    if (isLoading && room == null)
                      const CircularProgressIndicator(
                        color: dark,
                      ),

                    if (errorMessage != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: pink,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 35,
                              color: dark,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Unable to Create Room',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: dark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: dark),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: isLoading ? null : createRoom,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: lilac,
                                foregroundColor: dark,
                              ),
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (room != null) ...[
                      // ROOM PIN
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: lemon,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'ROOM PIN',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: dark,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SelectableText(
                              room.pin,
                              style: const TextStyle(
                                fontSize: 38,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 6,
                                color: dark,
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => copyPin(room.pin),
                              icon: const Icon(Icons.copy_rounded),
                              label: const Text('Copy Room PIN'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: dark,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // STUDENT LIST
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: green,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.groups_rounded,
                                  color: dark,
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Students Joined',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: dark,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${players.length}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: dark,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 25),

                            if (players.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.hourglass_empty_rounded,
                                        size: 35,
                                        color: dark,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Waiting for students to join...',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: dark),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            ...players.asMap().entries.map((entry) {
                              final index = entry.key;
                              final player = entry.value;

                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor:
                                      index.isEven ? lilac : pink,
                                  child: const Icon(
                                    Icons.person_rounded,
                                    color: dark,
                                  ),
                                ),
                                title: Text(
                                  player.name,
                                  style: const TextStyle(
                                    color: dark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF429B7E),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // REFRESH BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: refreshPlayers,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Refresh Students'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: lilac,
                            foregroundColor: dark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Student list updates automatically every 5 seconds.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: dark,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}