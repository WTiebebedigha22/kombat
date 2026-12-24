import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/game/arena_loader.dart';
import 'package:kombat/game/arena_stage.dart';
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

    test('registers all thirteen procedural stages in the selectable catalogue', () {
      final procedural = arenas.where((arena) => arena.environment.startsWith('procedural_')).toList();
      expect(procedural, hasLength(13));
      expect(procedural.map((arena) => arena.id).toSet(), hasLength(13));
    });

    test('loader creates a uniquely named stage for every arena id', () {
      final stages = ArenaId.values.map(ArenaLoader.create).toList();
      expect(stages, hasLength(13));
      expect(stages.map((stage) => stage.id).toSet(), hasLength(13));
      expect(stages.map((stage) => stage.displayName).toSet(), hasLength(13));
    });
  });
}
