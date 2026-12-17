import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/models/arena_data.dart';
import 'package:kombat/models/game_mode.dart';

void main() {
  group('GameRules', () {
    test('CPU modes enable the CPU opponent', () {
      for (final mode in [GameMode.story, GameMode.arcade, GameMode.versusCpu, GameMode.survival, GameMode.timeAttack]) {
        expect(GameRules.forMode(mode).cpuControlledPlayerTwo, isTrue);
      }
    });

    test('local versus and practice do not spawn a CPU opponent', () {
      expect(GameRules.forMode(GameMode.localVersus).cpuControlledPlayerTwo, isFalse);
      expect(GameRules.forMode(GameMode.practice).cpuControlledPlayerTwo, isFalse);
    });

    test('time attack configures a 99 second clock', () {
      expect(GameRules.forMode(GameMode.timeAttack).timeLimit, const Duration(seconds: 99));
    });
  });

  group('Arena catalogue', () {
    test('arena identifiers are unique', () {
      expect(arenas.map((arena) => arena.id).toSet().length, arenas.length);
    });

    test('includes multiple distinct cultural inspirations', () {
      expect(arenas.map((arena) => arena.culture).toSet().length, greaterThan(2));
    });
  });
}
