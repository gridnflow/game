import 'package:flutter/material.dart';
import 'features/game/presentation/pages/snake_game_page.dart';

void main() {
  runApp(const SnakeApp());
}

class SnakeApp extends StatelessWidget {
  const SnakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snake Game',
      theme: ThemeData.dark(),
      home: const SnakeGamePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
