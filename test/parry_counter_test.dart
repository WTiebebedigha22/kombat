import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/components/fighters/fighter_components.dart';
import 'package:kombat/components/fighters/fighter_state.dart';
import 'package:kombat/models/character_data.dart';

void main() {
  group('Parry and counter mechanics', () {
    late FighterComponent fighter;

    setUp(() {
      fighter = FighterComponent(side: FighterSide.left);
    });

    test('parry opens a timed window and consumes on a successful read', () {
      expect(fighter.performParry(), isTrue);
      expect(fighter.state, FighterState.parrying);
      expect(fighter.canParry, isTrue);
      expect(fighter.tryParry(), isTrue);
      expect(fighter.canParry, isFalse);
      expect(fighter.state, FighterState.idle);
    });

    test('parry cannot be restarted during its recovery cooldown', () {
      expect(fighter.performParry(), isTrue);
      expect(fighter.tryParry(), isTrue);
      expect(fighter.performParry(), isFalse);
    });

    test('counter stun interrupts the attacker', () {
      fighter.performPunch();
      fighter.applyCounterStun();
      expect(fighter.state, FighterState.hit);
      expect(fighter.canCancelAttack, isFalse);
    });
  });

  group('Character combat profiles', () {
    test('each roster character has distinct authored combat tuning', () {
      final profiles = characterRoster.map((c) => c.parryWindow).toSet();
      expect(profiles.length, greaterThan(1));
      expect(characterRoster.every((c) => c.punchStartupMultiplier > 0), isTrue);
      expect(characterRoster.every((c) => c.kickStartupMultiplier > 0), isTrue);
      expect(characterRoster.every((c) => c.counterDamage > 0), isTrue);
    });

    test('Zulu has the longest defensive parry window in the current roster', () {
      final zulu = characterRoster.firstWhere((c) => c.id == 'zulu-warrior');
      expect(zulu.parryWindow, 0.22);
      expect(zulu.counterDamage, 12);
    });
  });
}
