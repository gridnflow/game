import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/usecases/tick_game.dart';
import '../../data/repositories/game_repository_impl.dart';
import '../../../../core/constants/app_constants.dart';

class SnakeGamePage extends StatefulWidget {
  final GameRepositoryImpl repository;
  const SnakeGamePage({super.key, required this.repository});

  @override
  State<SnakeGamePage> createState() => _SnakeGamePageState();
}

class _SnakeGamePageState extends State<SnakeGamePage> {
  late final GameRepositoryImpl _repository;
  late final TickGame _tickGame;

  late GameState _gameState;
  Direction _nextDirection = Direction.right;
  Timer? _timer;
  Offset _swipeStart = Offset.zero;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository;
    _tickGame = TickGame(_repository);
    _startGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    _timer?.cancel();
    _gameState = _repository.startGame();
    _nextDirection = Direction.right;
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(milliseconds: AppConstants.tickRateForScore(_gameState.score)),
      (_) => _tick(),
    );
  }

  void _tick() {
    final prevScore = _gameState.score;
    setState(() {
      _gameState = _tickGame(_gameState, _nextDirection);
      if (_gameState.isGameOver) {
        _timer?.cancel();
        _repository.saveBestScore(_gameState.score);
        return;
      }
      // Speed up when crossing a new 5-point level
      if (_gameState.score != prevScore &&
          _gameState.score % 5 == 0) {
        _restartTimer();
      }
    });
  }

  void _changeDirection(Direction newDir) {
    _nextDirection = newDir;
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
                          painter: _SnakePainter(gameState: _gameState),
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
                'SCORE: ${_gameState.score}',
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'BEST: ${_gameState.bestScore}',
                style: TextStyle(
                  color: Colors.greenAccent.withValues(alpha: 0.5),
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          if (_gameState.isGameOver)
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
                      border: Border.all(color: Colors.greenAccent),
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
  final GameState gameState;

  const _SnakePainter({required this.gameState});

  @override
  void paint(Canvas canvas, Size size) {
    const gridSize = AppConstants.gridSize;
    final cellSize = size.width / gridSize;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0F3460),
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;
    for (int i = 0; i <= gridSize; i++) {
      final pos = i * cellSize;
      canvas.drawLine(Offset(pos, 0), Offset(pos, size.height), gridPaint);
      canvas.drawLine(Offset(0, pos), Offset(size.width, pos), gridPaint);
    }

    final food = gameState.food;
    canvas.drawOval(
      Rect.fromLTWH(
        food.x * cellSize + cellSize * 0.15,
        food.y * cellSize + cellSize * 0.15,
        cellSize * 0.7,
        cellSize * 0.7,
      ),
      Paint()..color = Colors.redAccent,
    );

    final snake = gameState.snake;
    for (int i = 0; i < snake.length; i++) {
      final seg = snake[i];
      final t = 1 - i / snake.length;
      final color = Color.lerp(Colors.green.shade700, Colors.greenAccent, t)!;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            seg.x * cellSize + 1,
            seg.y * cellSize + 1,
            cellSize - 2,
            cellSize - 2,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_SnakePainter old) => true;
}
