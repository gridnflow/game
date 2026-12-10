# Snake Game

A Flutter implementation of the classic Snake game, with swipe/D-pad controls, a progressive difficulty curve, and persisted high scores.

## Why this idea

Snake is a natural choice for exercising Flutter's `CustomPainter` and game-loop timing without the overhead of a full game engine, while the rules are simple enough to focus on clean architecture. The commit history shows the project moving from a flat MVP straight to a refactor into clean architecture (domain/data/presentation layers) with a progressive speed system — I used it as a small, finishable way to practice separating game logic from UI rather than just iterating in one file.

## How it works

- **Domain layer** (`domain/entities/game_state.dart`, `domain/usecases/tick_game.dart`): `GameState` is an immutable snapshot of the snake's body, food position, direction, score, and game-over flag. `TickGame` is a pure use case — given a state and the next requested direction, it computes the next state: resolves direction changes (rejecting 180° reversals), moves the head, checks wall/self collisions, grows the snake on food, and spawns new food at a random empty cell.
- **Data layer** (`data/repositories/game_repository_impl.dart`): starts a new game and persists the best score using `shared_preferences`.
- **Presentation layer** (`presentation/pages/snake_game_page.dart`): a `StatefulWidget` drives a `Timer.periodic` game loop, feeding swipe gestures (or D-pad taps) into `TickGame` each tick. Tick speed increases every 5 points scored, via `AppConstants.tickRateForScore()`, making the game progressively faster as the score climbs. The board itself is rendered with a `CustomPainter` that draws a grid, the food, and a gradient-colored snake body.
- Firebase Analytics and Google Sign-In are wired in via `pubspec.yaml` for basic usage tracking, and `shared_preferences` persists the best score across sessions.

## Running it

```bash
flutter pub get
flutter run
```
