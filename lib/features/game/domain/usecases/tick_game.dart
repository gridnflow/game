import 'dart:math';
import '../entities/game_state.dart';
import '../repositories/game_repository.dart';
import '../../../../core/constants/app_constants.dart';

class TickGame {
  final GameRepository repository;
  const TickGame(this.repository);

  GameState call(GameState state, Direction nextDirection) {
    if (state.isGameOver) return state;

    final direction = _resolveDirection(state.direction, nextDirection);
    final newHead = _nextHead(state.snake.first, direction);

    if (_isOutOfBounds(newHead) || state.snake.contains(newHead)) {
      final best = state.score > state.bestScore ? state.score : state.bestScore;
      return state.copyWith(isGameOver: true, bestScore: best);
    }

    final newSnake = [newHead, ...state.snake];
    final ateFood = newHead == state.food;

    if (!ateFood) newSnake.removeLast();

    final newScore = ateFood ? state.score + 1 : state.score;
    final newBest = newScore > state.bestScore ? newScore : state.bestScore;
    final newFood = ateFood ? _spawnFood(newSnake) : state.food;

    return state.copyWith(
      snake: newSnake,
      food: newFood,
      direction: direction,
      score: newScore,
      bestScore: newBest,
    );
  }

  Direction _resolveDirection(Direction current, Direction next) {
    if (next == Direction.up && current == Direction.down) return current;
    if (next == Direction.down && current == Direction.up) return current;
    if (next == Direction.left && current == Direction.right) return current;
    if (next == Direction.right && current == Direction.left) return current;
    return next;
  }

  Point<int> _nextHead(Point<int> head, Direction direction) {
    return switch (direction) {
      Direction.up => Point(head.x, head.y - 1),
      Direction.down => Point(head.x, head.y + 1),
      Direction.left => Point(head.x - 1, head.y),
      Direction.right => Point(head.x + 1, head.y),
    };
  }

  bool _isOutOfBounds(Point<int> p) =>
      p.x < 0 || p.x >= AppConstants.gridSize || p.y < 0 || p.y >= AppConstants.gridSize;

  Point<int> _spawnFood(List<Point<int>> snake) {
    final rand = Random();
    Point<int> pos;
    do {
      pos = Point(rand.nextInt(AppConstants.gridSize), rand.nextInt(AppConstants.gridSize));
    } while (snake.contains(pos));
    return pos;
  }
}
