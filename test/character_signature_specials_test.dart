import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/models/character_data.dart';

void main() {
  group('Character signature special profiles', () {
    test('every roster fighter has a named special move profile', () {
      expect(characterRoster, hasLength(16));
      for (final fighter in characterRoster) {
        expect(fighter.specialMoves, isNotEmpty, reason: fighter.id);
        final special = fighter.specialMoves.first;
        expect(special.isSpecial, isTrue, reason: fighter.id);
        expect(special.name, isNotEmpty);
        expect(special.damage, greaterThan(0));
        expect(special.range, greaterThan(0));
        expect(special.startupFrames, greaterThan(0));
        expect(special.activeFrames, greaterThan(0));
        expect(special.recoveryFrames, greaterThan(0));
        expect(special.meterCost, greaterThan(0));
      }
    });

    test('special profiles have meaningful character-specific tuning', () {
      final profiles = characterRoster.map((fighter) => fighter.specialMoves.first).toList();
      expect(profiles.map((move) => move.startupFrames).toSet().length, greaterThan(1));
      expect(profiles.map((move) => move.range).toSet().length, greaterThan(1));
      expect(profiles.map((move) => move.meterCost).toSet().length, greaterThan(1));
      expect(profiles.where((move) => move.launches), isNotEmpty);
    });
  });
}
