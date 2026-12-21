import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/models/boss_challenge.dart';
import 'package:kombat/models/arena_data.dart';
import 'package:kombat/models/character_data.dart';
import 'package:kombat/game/mode_progression.dart';
import 'package:kombat/models/game_mode.dart';

void main() {
  group('BossChallenge', () {
    test('defines five distinct escalating guardians', () {
      expect(BossChallenge.encounters, hasLength(5));
      expect(BossChallenge.opponentIds.toSet(), hasLength(5));
      for (var i = 1; i < BossChallenge.encounters.length; i++) {
        expect(BossChallenge.encounters[i].healthMultiplier,
            greaterThan(BossChallenge.encounters[i - 1].healthMultiplier));
        expect(BossChallenge.encounters[i].damageMultiplier,
            greaterThan(BossChallenge.encounters[i - 1].damageMultiplier));
      }
    });

    test('every guardian references a registered arena', () {
      final arenaIds = arenas.map((arena) => arena.id).toSet();
      for (final encounter in BossChallenge.encounters) {
        expect(
          arenaIds,
          contains(encounter.arenaId),
          reason: '${encounter.title} must use a registered arena',
        );
      }
    });

    test('empowers a boss without mutating the source roster character', () {
      final source = characterRoster.firstWhere((fighter) => fighter.id == 'anubis');
      final boss = BossChallenge.empoweredFighter(source, 2);
      expect(boss.id, source.id);
      expect(boss.health, greaterThan(source.health));
      expect(boss.punchDamage, greaterThan(source.punchDamage));
      expect(source.health, 110);
    });

    test('clamps encounter lookup to a valid guardian', () {
      expect(BossChallenge.encounterAt(999).fighterId, 'nana-buluku');
    });
  });

  group('Boss challenge progression', () {
    test('victories advance through all five bosses and crown the champion', () {
      final session = ModeProgression(
        mode: GameMode.bossChallenge,
        opponentIds: BossChallenge.opponentIds,
      )..start();
      for (var i = 0; i < 5; i++) {
        session.completeRound(playerWon: true);
      }
      expect(session.status, ModeSessionStatus.completed);
      expect(session.roundsWon, 5);
    });

    test('a loss ends the boss challenge immediately', () {
      final session = ModeProgression(
        mode: GameMode.bossChallenge,
        opponentIds: BossChallenge.opponentIds,
      )..start();
      session.completeRound(playerWon: true);
      session.completeRound(playerWon: false);
      expect(session.status, ModeSessionStatus.failed);
      expect(session.roundsWon, 1);
      expect(session.roundsLost, 1);
    });

    test('boss gauntlet resumes at a saved guardian index', () {
      final session = ModeProgression(
        mode: GameMode.bossChallenge,
        opponentIds: BossChallenge.opponentIds,
        startingOpponentIndex: 3,
      )..start();
      expect(session.currentOpponentId, 'mansa-musa');
    });
  });
}
