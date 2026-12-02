import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/game_provider.dart';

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
      ),
      home: const Scaffold(
        body: Center(
          child: Text('QKind App'),
        ),
      ),
    );
  }
}
