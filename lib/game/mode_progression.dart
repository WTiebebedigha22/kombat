import '../models/game_mode.dart';

enum ModeSessionStatus { ready, active, completed, failed }

/// Tracks mode-specific progression independently of character assets and
/// rendering. The game layer reports match outcomes; this class owns the
/// session rules and can therefore be tested deterministically.
class ModeProgression {
  final GameMode mode;
  final List<String> opponentIds;
  final Duration timeLimit;
  final int startingOpponentIndex;

  ModeSessionStatus status = ModeSessionStatus.ready;
  int opponentIndex;
  int roundsWon = 0;
  int roundsLost = 0;
  int survivalStreak = 0;
  int bestSurvivalStreak = 0;
  Duration remainingTime;

  ModeProgression({
    required this.mode,
    required List<String> opponentIds,
    this.timeLimit = const Duration(seconds: 99),
    this.startingOpponentIndex = 0,
  })  : opponentIds = List.unmodifiable(opponentIds),
        opponentIndex = startingOpponentIndex,
        remainingTime = timeLimit {
    if (opponentIds.isEmpty) {
      throw ArgumentError.value(opponentIds, 'opponentIds', 'Must not be empty');
    }
    if (startingOpponentIndex < 0 || startingOpponentIndex >= opponentIds.length) {
      throw ArgumentError.value(startingOpponentIndex, 'startingOpponentIndex', 'Must identify an available opponent');
    }
    if (timeLimit <= Duration.zero) {
      throw ArgumentError.value(timeLimit, 'timeLimit', 'Must be positive');
    }
  }

  String get currentOpponentId =>
      opponentIds[opponentIndex % opponentIds.length];

  int get opponentsDefeated => roundsWon;

  /// Arcade and Survival both ramp CPU difficulty as the run progresses.
  AiDifficulty get currentDifficulty {
    final progress = mode == GameMode.survival ? survivalStreak : opponentIndex;
    if (progress >= 4) return AiDifficulty.champion;
    if (progress >= 2) return AiDifficulty.adept;
    return AiDifficulty.novice;
  }

  bool get isTerminal =>
      status == ModeSessionStatus.completed ||
      status == ModeSessionStatus.failed;

  void start() {
    if (status != ModeSessionStatus.ready) return;
    status = ModeSessionStatus.active;
  }

  /// Advances the Time Attack clock. Other modes ignore elapsed time.
  void update(Duration elapsed) {
    if (status != ModeSessionStatus.active ||
        mode != GameMode.timeAttack ||
        elapsed <= Duration.zero) {
      return;
    }

    remainingTime -= elapsed;
    if (remainingTime <= Duration.zero) {
      remainingTime = Duration.zero;
      status = ModeSessionStatus.failed;
    }
  }

  /// Reports the outcome of one completed match.
  void completeRound({required bool playerWon}) {
    if (status != ModeSessionStatus.active) return;

    if (!playerWon) {
      roundsLost++;
      survivalStreak = 0;
      status = ModeSessionStatus.failed;
      return;
    }

    roundsWon++;
    survivalStreak++;
    if (survivalStreak > bestSurvivalStreak) {
      bestSurvivalStreak = survivalStreak;
    }

    switch (mode) {
      case GameMode.story:
      case GameMode.arcade:
      case GameMode.tournament:
      case GameMode.bossChallenge:
      case GameMode.timeAttack:
        opponentIndex++;
        if (opponentIndex >= opponentIds.length) {
          status = ModeSessionStatus.completed;
        }
      case GameMode.survival:
        opponentIndex = (opponentIndex + 1) % opponentIds.length;
      case GameMode.bossChallenge:
      case GameMode.versusCpu:
      case GameMode.localVersus:
      case GameMode.practice:
        status = ModeSessionStatus.completed;
    }
  }

  /// Starts a fresh run while retaining this run's best survival streak.
  void restart() {
    status = ModeSessionStatus.ready;
    opponentIndex = 0;
    roundsWon = 0;
    roundsLost = 0;
    survivalStreak = 0;
    remainingTime = timeLimit;
  }
}
