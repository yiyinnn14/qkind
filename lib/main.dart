
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/game_provider.dart';
import 'screens/join_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameProvider(),
      child: const QKindApp(),
    ),
  );
}

class QKindApp extends StatelessWidget {
  const QKindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QKind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const JoinScreen(),
    );
  }
}
