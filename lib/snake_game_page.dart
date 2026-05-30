import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

enum Direction { up, down, left, right }

class SnakeGamePage extends StatefulWidget {
  const SnakeGamePage({super.key});

  @override
  State<SnakeGamePage> createState() => _SnakeGamePageState();
}

class _SnakeGamePageState extends State<SnakeGamePage> {
  static const int gridSize = 20;
  static const Duration tickRate = Duration(milliseconds: 180);

  List<Point<int>> snake = [];
  Point<int> food = const Point(0, 0);
  Direction direction = Direction.right;
  Direction nextDirection = Direction.right;
  bool isGameOver = false;
  int score = 0;
  int bestScore = 0;
  Timer? timer;

  Offset _swipeStart = Offset.zero;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    timer?.cancel();
    snake = [
      const Point(10, 10),
      const Point(9, 10),
      const Point(8, 10),
    ];
    direction = Direction.right;
    nextDirection = Direction.right;
    score = 0;
    isGameOver = false;
    _spawnFood();
    timer = Timer.periodic(tickRate, (_) => _tick());
  }

  void _spawnFood() {
    final rand = Random();
    Point<int> newFood;
    do {
      newFood = Point(rand.nextInt(gridSize), rand.nextInt(gridSize));
    } while (snake.contains(newFood));
    food = newFood;
  }

  void _tick() {
    setState(() {
      direction = nextDirection;

      final head = snake.first;
      final Point<int> newHead;
      switch (direction) {
        case Direction.up:
          newHead = Point(head.x, head.y - 1);
        case Direction.down:
          newHead = Point(head.x, head.y + 1);
        case Direction.left:
          newHead = Point(head.x - 1, head.y);
        case Direction.right:
          newHead = Point(head.x + 1, head.y);
      }

      if (newHead.x < 0 ||
          newHead.x >= gridSize ||
          newHead.y < 0 ||
          newHead.y >= gridSize ||
          snake.contains(newHead)) {
        _gameOver();
        return;
      }

      snake.insert(0, newHead);

      if (newHead == food) {
        score++;
        if (score > bestScore) bestScore = score;
        _spawnFood();
      } else {
        snake.removeLast();
      }
    });
  }

  void _gameOver() {
    timer?.cancel();
    isGameOver = true;
  }

  void _changeDirection(Direction newDir) {
    if (newDir == Direction.up && direction == Direction.down) return;
    if (newDir == Direction.down && direction == Direction.up) return;
    if (newDir == Direction.left && direction == Direction.right) return;
    if (newDir == Direction.right && direction == Direction.left) return;
    nextDirection = newDir;
  }

  void _onPanStart(DragStartDetails details) {
    _swipeStart = details.localPosition;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final dx = details.localPosition.dx - _swipeStart.dx;
    final dy = details.localPosition.dy - _swipeStart.dy;
    if (dx.abs() < 20 && dy.abs() < 20) return;

    if (dx.abs() > dy.abs()) {
      _changeDirection(dx > 0 ? Direction.right : Direction.left);
    } else {
      _changeDirection(dy > 0 ? Direction.down : Direction.up);
    }
    _swipeStart = details.localPosition;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.greenAccent, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: CustomPaint(
                          painter: _SnakePainter(
                            snake: snake,
                            food: food,
                            gridSize: gridSize,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _buildDpad(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SCORE: $score',
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'BEST: $bestScore',
                style: TextStyle(
                  color: Colors.greenAccent.withValues(alpha: 0.5),
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          if (isGameOver)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'GAME OVER',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                GestureDetector(
                  onTap: _startGame,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.greenAccent.withValues(alpha: 1)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '다시 시작',
                      style: TextStyle(color: Colors.greenAccent, fontSize: 13),
                    ),
                  ),
                ),
              ],
            )
          else
            GestureDetector(
              onTap: _startGame,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.4)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '재시작',
                  style: TextStyle(
                    color: Colors.greenAccent.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDpad() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          _arrowButton(Icons.keyboard_arrow_up_rounded, Direction.up),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _arrowButton(Icons.keyboard_arrow_left_rounded, Direction.left),
              const SizedBox(width: 56),
              _arrowButton(Icons.keyboard_arrow_right_rounded, Direction.right),
            ],
          ),
          _arrowButton(Icons.keyboard_arrow_down_rounded, Direction.down),
        ],
      ),
    );
  }

  Widget _arrowButton(IconData icon, Direction dir) {
    return GestureDetector(
      onTap: () => _changeDirection(dir),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.greenAccent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: Colors.greenAccent, size: 32),
      ),
    );
  }
}

class _SnakePainter extends CustomPainter {
  final List<Point<int>> snake;
  final Point<int> food;
  final int gridSize;

  const _SnakePainter({
    required this.snake,
    required this.food,
    required this.gridSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / gridSize;

    // Background
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0F3460),
    );

    // Grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;
    for (int i = 0; i <= gridSize; i++) {
      final pos = i * cellSize;
      canvas.drawLine(Offset(pos, 0), Offset(pos, size.height), gridPaint);
      canvas.drawLine(Offset(0, pos), Offset(size.width, pos), gridPaint);
    }

    // Food
    final foodRect = Rect.fromLTWH(
      food.x * cellSize + cellSize * 0.15,
      food.y * cellSize + cellSize * 0.15,
      cellSize * 0.7,
      cellSize * 0.7,
    );
    canvas.drawOval(foodRect, Paint()..color = Colors.redAccent);

    // Snake
    for (int i = 0; i < snake.length; i++) {
      final seg = snake[i];
      final t = 1 - i / snake.length;
      final color = Color.lerp(Colors.green.shade700, Colors.greenAccent, t)!;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          seg.x * cellSize + 1,
          seg.y * cellSize + 1,
          cellSize - 2,
          cellSize - 2,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(rect, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_SnakePainter old) => true;
}
