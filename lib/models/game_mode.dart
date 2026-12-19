enum GameMode { story, arcade, tournament, bossChallenge, versusCpu, localVersus, practice, survival, timeAttack }
enum AiDifficulty { novice, adept, champion }

class GameRules {
  final GameMode mode;
  final AiDifficulty difficulty;
  final int roundsToWin;
  final Duration? timeLimit;
  final bool cpuControlledPlayerTwo;
  const GameRules({required this.mode, this.difficulty = AiDifficulty.adept, this.roundsToWin = 2, this.timeLimit, this.cpuControlledPlayerTwo = false});
  factory GameRules.forMode(GameMode mode, {AiDifficulty difficulty = AiDifficulty.adept}) {
    switch (mode) {
      case GameMode.story: return GameRules(mode: mode, difficulty: difficulty, cpuControlledPlayerTwo: true);
      case GameMode.arcade: return GameRules(mode: mode, difficulty: difficulty, cpuControlledPlayerTwo: true);
      case GameMode.tournament: return GameRules(mode: mode, difficulty: difficulty, cpuControlledPlayerTwo: true);
      case GameMode.bossChallenge: return GameRules(mode: mode, difficulty: difficulty, cpuControlledPlayerTwo: true);
      case GameMode.versusCpu: return GameRules(mode: mode, difficulty: difficulty, cpuControlledPlayerTwo: true);
      case GameMode.localVersus: return GameRules(mode: mode);
      case GameMode.practice: return GameRules(mode: mode, roundsToWin: 1);
      case GameMode.survival: return GameRules(mode: mode, difficulty: difficulty, roundsToWin: 1, cpuControlledPlayerTwo: true);
      case GameMode.timeAttack: return GameRules(mode: mode, difficulty: difficulty, roundsToWin: 1, timeLimit: const Duration(seconds: 99), cpuControlledPlayerTwo: true);
    }
  }
}