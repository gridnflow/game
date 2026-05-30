import 'dart:math';

enum Direction { up, down, left, right }

class GameState {
  final List<Point<int>> snake;
  final Point<int> food;
  final Direction direction;
  final int score;
  final int bestScore;
  final bool isGameOver;

  const GameState({
    required this.snake,
    required this.food,
    required this.direction,
    required this.score,
    required this.bestScore,
    required this.isGameOver,
  });

  GameState copyWith({
    List<Point<int>>? snake,
    Point<int>? food,
    Direction? direction,
    int? score,
    int? bestScore,
    bool? isGameOver,
  }) {
    return GameState(
      snake: snake ?? this.snake,
      food: food ?? this.food,
      direction: direction ?? this.direction,
      score: score ?? this.score,
      bestScore: bestScore ?? this.bestScore,
      isGameOver: isGameOver ?? this.isGameOver,
    );
  }
}
