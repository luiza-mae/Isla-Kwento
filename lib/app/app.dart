import 'package:flutter/material.dart';
import '../screens/session_game.dart';
import 'theme.dart';

class IslaKwentoApp extends StatelessWidget {
  const IslaKwentoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ISLA KWENTO',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SessionGame(),
    );
  }
}
