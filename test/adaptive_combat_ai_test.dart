import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/components/fighters/fighter_state.dart';
import 'package:kombat/systems/combat_ai.dart';

void main() {
  group('OpponentMoveProfile', () {
    test('starts with neutral defensive expectations', () {
      final profile = OpponentMoveProfile();

      expect(profile.blockProbability(FighterState.punching), 0.55);
      expect(profile.blockProbability(FighterState.kicking), 0.55);
    });

    test('learns repeated punch preference', () {
      final profile = OpponentMoveProfile();

      for (var i = 0; i < 4; i++) {
        profile.observe(FighterState.punching);
        profile.observe(FighterState.idle);
      }
      profile.observe(FighterState.kicking);
      profile.observe(FighterState.idle);

      expect(profile.punches, 4);
      expect(profile.kicks, 1);
      expect(
        profile.blockProbability(FighterState.punching),
        greaterThan(profile.blockProbability(FighterState.kicking)),
      );
    });

    test('does not count the same active attack state every frame', () {
      final profile = OpponentMoveProfile();
      profile.observe(FighterState.kicking);
      profile.observe(FighterState.kicking);
      profile.observe(FighterState.kicking);

      expect(profile.kicks, 1);
    });

    test('ignores non-attack states when calculating defense', () {
      final profile = OpponentMoveProfile();

      expect(profile.blockProbability(FighterState.idle), 0);
    });

    test('resets learned tendencies', () {
      final profile = OpponentMoveProfile();
      profile.observe(FighterState.punching);
      profile.reset();

      expect(profile.totalAttacks, 0);
      expect(profile.blockProbability(FighterState.punching), 0.55);
    });
  });
}
