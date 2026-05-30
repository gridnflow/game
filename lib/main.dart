import 'package:flutter/material.dart';
import 'features/game/data/repositories/game_repository_impl.dart';
import 'features/game/presentation/pages/snake_game_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = GameRepositoryImpl();
  await repository.init();
  runApp(SnakeApp(repository: repository));
}

class SnakeApp extends StatelessWidget {
  final GameRepositoryImpl repository;
  const SnakeApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snake Game',
      theme: ThemeData.dark(),
      home: SnakeGamePage(repository: repository),
      debugShowCheckedModeBanner: false,
    );
  }
}
