abstract class AppConstants {
  static const String appName = 'Snake Game';
  static const String privacyPolicyUrl = 'https://gridnflow.com/privacy';
  static const int gridSize = 20;

  static const int _baseTickMs = 300;
  static const int _minTickMs = 80;
  static const int _speedStepMs = 30;
  static const int _scorePerLevel = 5;

  // Returns tick interval in ms, decreasing every 5 points.
  static int tickRateForScore(int score) {
    final level = score ~/ _scorePerLevel;
    final ms = _baseTickMs - level * _speedStepMs;
    return ms.clamp(_minTickMs, _baseTickMs);
  }
}
