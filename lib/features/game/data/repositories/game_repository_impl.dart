import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/repositories/game_repository.dart';
import '../../../../core/constants/app_constants.dart';

class GameRepositoryImpl implements GameRepository {
  static const _bestScoreKey = 'best_score';

  int _bestScore = 0;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _bestScore = prefs.getInt(_bestScoreKey) ?? 0;
  }

  @override
  GameState startGame() {
    final snake = [
      const Point(10, 10),
      const Point(9, 10),
      const Point(8, 10),
    ];
    return GameState(
      snake: snake,
      food: _spawnFood(snake),
      direction: Direction.right,
      score: 0,
      bestScore: _bestScore,
      isGameOver: false,
    );
  }

  @override
  GameState tick(GameState state, Direction nextDirection) {
    throw UnimplementedError('Use TickGame use case directly');
  }

  @override
  int loadBestScore() => _bestScore;

  @override
  Future<void> saveBestScore(int score) async {
    if (score > _bestScore) {
      _bestScore = score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestScoreKey, _bestScore);
    }
  }

  Point<int> _spawnFood(List<Point<int>> snake) {
    final rand = Random();
    Point<int> pos;
    do {
      pos = Point(rand.nextInt(AppConstants.gridSize), rand.nextInt(AppConstants.gridSize));
    } while (snake.contains(pos));
    return pos;
  }
}
