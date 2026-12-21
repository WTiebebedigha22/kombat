import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Deterministic single-elimination path for the selected champion.
/// The player is seed 1; the remaining roster members fill seeds 2..N.
class TournamentBracket {
  static const _eightSeedPath = [8, 4, 5, 2, 7, 3, 6];
  static const _sixteenSeedPath = [
    16, 8, 9, 4, 13, 5, 12, 2, 15, 7, 10, 3, 14, 6, 11,
  ];

  static List<String> opponentsFor({
    required List<String> rosterIds,
    required String championId,
    required int size,
  }) {
    if (size != 8 && size != 16) {
      throw ArgumentError.value(size, 'size', 'Tournament size must be 8 or 16');
    }
    if (rosterIds.toSet().length < size || !rosterIds.contains(championId)) {
      throw ArgumentError('Roster must contain the selected champion and enough unique entrants.');
    }
    final seededEntrants = rosterIds.where((id) => id != championId).take(size - 1).toList();
    final path = size == 8 ? _eightSeedPath : _sixteenSeedPath;
    return List.unmodifiable(path.map((seed) => seededEntrants[seed - 2]));
  }

  static String roundName(int size, int matchIndex) {
    final remaining = size >> matchIndex;
    switch (remaining) {
      case 16: return 'ROUND OF 16';
      case 8: return 'QUARTER-FINAL';
      case 4: return 'SEMI-FINAL';
      case 2: return 'GRAND FINAL';
      default: return 'TOURNAMENT';
    }
  }
}

class TournamentProgress {
  final String championId;
  final String arenaId;
  final String difficulty;
  final int size;
  final int nextMatchIndex;
  final int victories;
  final bool failed;
  final bool completed;

  const TournamentProgress({
    required this.championId,
    required this.arenaId,
    required this.difficulty,
    required this.size,
    required this.nextMatchIndex,
    required this.victories,
    this.failed = false,
    this.completed = false,
  });

  Map<String, Object?> toJson() => {
    'championId': championId,
    'arenaId': arenaId,
    'difficulty': difficulty,
    'size': size,
    'nextMatchIndex': nextMatchIndex,
    'victories': victories,
    'failed': failed,
    'completed': completed,
  };

  factory TournamentProgress.fromJson(Map<String, dynamic> json) => TournamentProgress(
    championId: json['championId'] as String,
    arenaId: json['arenaId'] as String,
    difficulty: json['difficulty'] as String,
    size: (json['size'] as num).toInt(),
    nextMatchIndex: (json['nextMatchIndex'] as num).toInt(),
    victories: (json['victories'] as num).toInt(),
    failed: json['failed'] as bool? ?? false,
    completed: json['completed'] as bool? ?? false,
  );
}

class TournamentProgressStore {
  static const _key = 'kombat.tournament_progress.v1';

  Future<TournamentProgress?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null) return null;
    try {
      final progress = TournamentProgress.fromJson(
        jsonDecode(encoded) as Map<String, dynamic>,
      );
      if ((progress.size != 8 && progress.size != 16) ||
          progress.nextMatchIndex < 0 ||
          progress.nextMatchIndex >= progress.size - 1) {
        await preferences.remove(_key);
        return null;
      }
      return progress;
    } on FormatException {
      await preferences.remove(_key);
      return null;
    } on TypeError {
      await preferences.remove(_key);
      return null;
    }
  }

  Future<void> save(TournamentProgress progress) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(progress.toJson()));
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
