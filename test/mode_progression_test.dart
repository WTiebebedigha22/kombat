import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/game/mode_progression.dart';
import 'package:kombat/models/game_mode.dart';

void main() {
  const opponents = ['sango', 'oshun', 'oya'];

  group('ModeProgression', () {
    test('story mode advances through a finite campaign and completes', () {
      final session = ModeProgression(mode: GameMode.story, opponentIds: ['anansi', 'anubis']);
      session.start();
      expect(session.currentOpponentId, 'anansi');
      session.completeRound(playerWon: true);
      expect(session.currentOpponentId, 'anubis');
      expect(session.status, ModeSessionStatus.active);
      session.completeRound(playerWon: true);
      expect(session.status, ModeSessionStatus.completed);
    });

    test('story progression can resume from a saved chapter index', () {
      final session = ModeProgression(
        mode: GameMode.story,
        opponentIds: ['anansi', 'anubis', 'oya'],
        startingOpponentIndex: 1,
      )..start();
      expect(session.currentOpponentId, 'anubis');
      session.completeRound(playerWon: true);
      expect(session.currentOpponentId, 'oya');
      expect(session.roundsWon, 1);
    });

    test('rejects a resume index outside the campaign', () {
      expect(
        () => ModeProgression(mode: GameMode.story, opponentIds: ['anansi'], startingOpponentIndex: 1),
        throwsArgumentError,
      );
    });

    test('arcade advances through the ladder and completes after the final rival', () {
      final session = ModeProgression(
        mode: GameMode.arcade,
        opponentIds: opponents,
      );

      expect(session.status, ModeSessionStatus.ready);
      session.start();
      expect(session.currentOpponentId, 'sango');
      expect(session.currentDifficulty, AiDifficulty.novice);

      session.completeRound(playerWon: true);
      expect(session.currentOpponentId, 'oshun');
      expect(session.roundsWon, 1);

      session.completeRound(playerWon: true);
      expect(session.currentOpponentId, 'oya');
      expect(session.currentDifficulty, AiDifficulty.adept);

      session.completeRound(playerWon: true);
      expect(session.status, ModeSessionStatus.completed);
      expect(session.opponentsDefeated, 3);
    });


    test('tournament advances through a finite knockout path', () {
      final session = ModeProgression(
        mode: GameMode.tournament,
        opponentIds: ['seed-8', 'seed-4', 'seed-2'],
      )..start();
      expect(session.currentOpponentId, 'seed-8');
      session.completeRound(playerWon: true);
      expect(session.currentOpponentId, 'seed-4');
      expect(session.status, ModeSessionStatus.active);
      session.completeRound(playerWon: true);
      session.completeRound(playerWon: true);
      expect(session.status, ModeSessionStatus.completed);
      expect(session.roundsWon, 3);
    });

    test('a tournament loss immediately eliminates the player', () {
      final session = ModeProgression(
        mode: GameMode.tournament,
        opponentIds: ['seed-8', 'seed-4', 'seed-2'],
      )..start();
      session.completeRound(playerWon: false);
      expect(session.status, ModeSessionStatus.failed);
      expect(session.roundsLost, 1);
    });

    test('losing an arcade fight ends the run', () {
      final session = ModeProgression(
        mode: GameMode.arcade,
        opponentIds: opponents,
      )..start();

      session.completeRound(playerWon: false);

      expect(session.status, ModeSessionStatus.failed);
      expect(session.roundsLost, 1);
      expect(session.opponentIndex, 0);
    });

    test('survival cycles opponents and tracks the current and best streak', () {
      final session = ModeProgression(
        mode: GameMode.survival,
        opponentIds: opponents,
      )..start();

      for (var i = 0; i < 4; i++) {
        session.completeRound(playerWon: true);
      }

      expect(session.currentOpponentId, 'oshun');
      expect(session.survivalStreak, 4);
      expect(session.bestSurvivalStreak, 4);
      expect(session.status, ModeSessionStatus.active);

      session.completeRound(playerWon: false);
      expect(session.survivalStreak, 0);
      expect(session.bestSurvivalStreak, 4);
      expect(session.status, ModeSessionStatus.failed);
    });

    test('time attack expires at zero and cannot go negative', () {
      final session = ModeProgression(
        mode: GameMode.timeAttack,
        opponentIds: opponents,
        timeLimit: const Duration(seconds: 10),
      )..start();

      session.update(const Duration(seconds: 7));
      expect(session.remainingTime, const Duration(seconds: 3));

      session.update(const Duration(seconds: 5));
      expect(session.remainingTime, Duration.zero);
      expect(session.status, ModeSessionStatus.failed);
    });

    test('time attack completes when the ladder is cleared before timeout', () {
      final session = ModeProgression(
        mode: GameMode.timeAttack,
        opponentIds: opponents,
      )..start();

      for (var i = 0; i < opponents.length; i++) {
        session.completeRound(playerWon: true);
      }

      expect(session.status, ModeSessionStatus.completed);
      expect(session.remainingTime, const Duration(seconds: 99));
    });

    test('single-fight modes complete after a win', () {
      for (final mode in [
        GameMode.versusCpu,
        GameMode.localVersus,
        GameMode.practice,
      ]) {
        final session = ModeProgression(
          mode: mode,
          opponentIds: opponents,
        )..start();

        session.completeRound(playerWon: true);
        expect(session.status, ModeSessionStatus.completed, reason: '$mode');
      }
    });

    test('restart resets the run but retains best survival streak', () {
      final session = ModeProgression(
        mode: GameMode.survival,
        opponentIds: opponents,
      )..start();

      session.completeRound(playerWon: true);
      session.completeRound(playerWon: true);
      session.restart();

      expect(session.status, ModeSessionStatus.ready);
      expect(session.survivalStreak, 0);
      expect(session.bestSurvivalStreak, 2);
      expect(session.opponentIndex, 0);
    });

    test('rejects an empty opponent roster', () {
      expect(
        () => ModeProgression(mode: GameMode.arcade, opponentIds: []),
        throwsArgumentError,
      );
    });
  });
}
