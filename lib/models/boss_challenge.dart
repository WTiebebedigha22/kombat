import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'character_data.dart';

class BossEncounter {
  final String fighterId;
  final String title;
  final String arenaId;
  final String introduction;
  final double healthMultiplier;
  final double damageMultiplier;

  const BossEncounter({
    required this.fighterId,
    required this.title,
    required this.arenaId,
    required this.introduction,
    required this.healthMultiplier,
    required this.damageMultiplier,
  });
}

class BossChallenge {
  static const encounters = <BossEncounter>[
    BossEncounter(fighterId: 'anubis', title: 'GATEKEEPER OF THE DUAT', arenaId: 'kingdom-of-kush', introduction: 'The first seal is guarded by the keeper of the scales.', healthMultiplier: 1.25, damageMultiplier: 1.08),
    BossEncounter(fighterId: 'sango', title: 'LORD OF THE THUNDER CROWN', arenaId: 'storm-throne', introduction: 'Thunder answers every careless step. Hold your ground.', healthMultiplier: 1.4, damageMultiplier: 1.15),
    BossEncounter(fighterId: 'amanirenas', title: 'THE UNBROKEN KANDAKE', arenaId: 'great-rift', introduction: 'A sovereign tactician stands between you and the final trials.', healthMultiplier: 1.55, damageMultiplier: 1.22),
    BossEncounter(fighterId: 'mansa-musa', title: 'THE GOLDEN SOVEREIGN', arenaId: 'baobab-ancestral-ground', introduction: 'The wealth of an empire becomes the weight of your challenge.', healthMultiplier: 1.7, damageMultiplier: 1.3),
    BossEncounter(fighterId: 'nana-buluku', title: 'THE FIRST DAWN', arenaId: 'ile-ife-courtyard', introduction: 'The final guardian tests every lesson learned in the gauntlet.', healthMultiplier: 1.9, damageMultiplier: 1.38),
  ];

  static List<String> get opponentIds =>
      List.unmodifiable(encounters.map((encounter) => encounter.fighterId));

  static BossEncounter encounterAt(int index) => encounters[index.clamp(0, encounters.length - 1)];

  static CharacterData empoweredFighter(CharacterData base, int index) {
    final encounter = encounterAt(index);
    return CharacterData(
      id: base.id, name: base.name, culture: base.culture,
      description: base.description, health: base.health * encounter.healthMultiplier,
      speed: base.speed, punchDamage: base.punchDamage * encounter.damageMultiplier,
      kickDamage: base.kickDamage * encounter.damageMultiplier,
      specialDamage: base.specialDamage * encounter.damageMultiplier,
      specialRange: base.specialRange, specialMoveName: base.specialMoveName,
      specialMoveDescription: base.specialMoveDescription, specialMoves: base.specialMoves,
      modelPath: base.modelPath, portraitPath: base.portraitPath,
      usesPlaceholderModel: base.usesPlaceholderModel,
      punchStartupMultiplier: base.punchStartupMultiplier,
      kickStartupMultiplier: base.kickStartupMultiplier,
      parryWindow: base.parryWindow, counterDamage: base.counterDamage,
    );
  }
}

class BossChallengeProgress {
  final String championId;
  final String arenaId;
  final String difficulty;
  final int nextBossIndex;
  final int victories;
  final bool failed;
  final bool completed;

  const BossChallengeProgress({
    required this.championId, required this.arenaId, required this.difficulty,
    required this.nextBossIndex, required this.victories,
    this.failed = false, this.completed = false,
  });

  Map<String, Object?> toJson() => {
    'championId': championId, 'arenaId': arenaId, 'difficulty': difficulty,
    'nextBossIndex': nextBossIndex, 'victories': victories,
    'failed': failed, 'completed': completed,
  };

  factory BossChallengeProgress.fromJson(Map<String, dynamic> json) =>
      BossChallengeProgress(
        championId: json['championId'] as String,
        arenaId: json['arenaId'] as String,
        difficulty: json['difficulty'] as String,
        nextBossIndex: (json['nextBossIndex'] as num).toInt(),
        victories: (json['victories'] as num).toInt(),
        failed: json['failed'] as bool? ?? false,
        completed: json['completed'] as bool? ?? false,
      );
}

class BossChallengeProgressStore {
  static const _key = 'kombat.boss_challenge_progress.v1';

  Future<BossChallengeProgress?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_key);
    if (encoded == null) return null;
    try {
      final progress = BossChallengeProgress.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
      if (progress.nextBossIndex < 0 || progress.nextBossIndex >= BossChallenge.encounters.length) {
        await prefs.remove(_key);
        return null;
      }
      return progress;
    } on FormatException {
      await prefs.remove(_key);
      return null;
    } on TypeError {
      await prefs.remove(_key);
      return null;
    }
  }

  Future<void> save(BossChallengeProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(progress.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
