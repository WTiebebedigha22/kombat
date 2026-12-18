import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/game/tournament_progress_store.dart';

void main() {
  const roster = [
    'horus', 'anubis', 'maasai-warrior', 'zulu-warrior',
    'african-king', 'pharaoh', 'sango', 'oshun',
    'oya', 'anansi', 'mami-wata', 'nana-buluku',
    'yemoja', 'queen-amina', 'amanirenas', 'mansa-musa',
  ];

  group('TournamentBracket', () {
    test('creates a seven-match path for an eight-fighter bracket', () {
      final opponents = TournamentBracket.opponentsFor(
        rosterIds: roster,
        championId: 'horus',
        size: 8,
      );
      expect(opponents, hasLength(7));
      expect(opponents.toSet(), hasLength(7));
      expect(opponents.first, 'mansa-musa');
    });

    test('creates a fifteen-match path covering every other roster fighter', () {
      final opponents = TournamentBracket.opponentsFor(
        rosterIds: roster,
        championId: 'horus',
        size: 16,
      );
      expect(opponents, hasLength(15));
      expect(opponents.toSet(), hasLength(15));
      expect(opponents.toSet(), roster.where((id) => id != 'horus').toSet());
    });

    test('rejects unsupported bracket sizes and invalid champions', () {
      expect(
        () => TournamentBracket.opponentsFor(
          rosterIds: roster,
          championId: 'horus',
          size: 12,
        ),
        throwsArgumentError,
      );
      expect(
        () => TournamentBracket.opponentsFor(
          rosterIds: roster,
          championId: 'unknown',
          size: 8,
        ),
        throwsArgumentError,
      );
    });

    test('labels each stage of both tournament sizes', () {
      expect(TournamentBracket.roundName(8, 0), 'QUARTER-FINAL');
      expect(TournamentBracket.roundName(8, 1), 'SEMI-FINAL');
      expect(TournamentBracket.roundName(8, 2), 'GRAND FINAL');
      expect(TournamentBracket.roundName(16, 0), 'ROUND OF 16');
      expect(TournamentBracket.roundName(16, 1), 'QUARTER-FINAL');
      expect(TournamentBracket.roundName(16, 3), 'GRAND FINAL');
    });
  });

  group('TournamentProgress', () {
    test('round-trips an active tournament save', () {
      const progress = TournamentProgress(
        championId: 'queen-amina',
        arenaId: 'ile-ife-courtyard',
        difficulty: 'adept',
        size: 16,
        nextMatchIndex: 2,
        victories: 2,
      );
      final decoded = TournamentProgress.fromJson(
        jsonDecode(jsonEncode(progress.toJson())) as Map<String, dynamic>,
      );
      expect(decoded.championId, progress.championId);
      expect(decoded.size, 16);
      expect(decoded.nextMatchIndex, 2);
      expect(decoded.victories, 2);
      expect(decoded.failed, isFalse);
      expect(decoded.completed, isFalse);
    });

    test('persists elimination and champion outcomes', () {
      const eliminated = TournamentProgress(
        championId: 'yemoja',
        arenaId: 'ile-ife-courtyard',
        difficulty: 'novice',
        size: 8,
        nextMatchIndex: 1,
        victories: 1,
        failed: true,
      );
      const champion = TournamentProgress(
        championId: 'mansa-musa',
        arenaId: 'ile-ife-courtyard',
        difficulty: 'champion',
        size: 8,
        nextMatchIndex: 2,
        victories: 3,
        completed: true,
      );
      expect(TournamentProgress.fromJson(eliminated.toJson()).failed, isTrue);
      expect(TournamentProgress.fromJson(champion.toJson()).completed, isTrue);
    });
  });
}
