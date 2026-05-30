import '../entities/game_state.dart';

abstract class GameRepository {
  GameState startGame();
  GameState tick(GameState state, Direction nextDirection);
  int loadBestScore();
  Future<void> saveBestScore(int score);
}
