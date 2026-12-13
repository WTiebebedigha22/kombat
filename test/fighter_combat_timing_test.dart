import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/components/fighters/fighter_components.dart';
import 'package:kombat/components/fighters/fighter_state.dart';

void main() {
  group('Fighter combat timing', () {
    test('punch hitbox appears after startup and expires after active frames', () {
      final fighter = FighterComponent(side: FighterSide.left);
      fighter.performPunch();

      fighter.update(0.05);
      expect(fighter.hitboxes, isEmpty);

      fighter.update(0.04);
      expect(fighter.hitboxes, hasLength(1));
      expect(fighter.hitboxes.single.damage, fighter.punchDamage);

      fighter.update(0.06);
      expect(fighter.hitboxes, isEmpty);
      expect(fighter.state, FighterState.punching);
    });

    test('blocking reduces incoming damage to twenty percent', () {
      final fighter = FighterComponent(side: FighterSide.left);
      fighter.block();
      fighter.takeDamage(50);

      expect(fighter.health, 90);
      expect(fighter.state, FighterState.blocking);
    });

    test('lethal damage enters knockout state and clamps health at zero', () {
      final fighter = FighterComponent(side: FighterSide.left);
      fighter.takeDamage(150);

      expect(fighter.health, 0);
      expect(fighter.state, FighterState.knockedDown);
    });

    test('nonlethal damage enters hit reaction state', () {\n      final fighter = FighterComponent(side: FighterSide.left);\n      fighter.takeDamage(20);\n\n      expect(fighter.health, 80);\n      expect(fighter.state, FighterState.hit);\n    });\n\n    test('round reset restores health, position and combat state', () {
      final fighter = FighterComponent(side: FighterSide.left);
      fighter.takeDamage(35);
      fighter.resetForRound(x: -3);

      expect(fighter.health, fighter.maxHealth);
      expect(fighter.position.x, -3);
      expect(fighter.position.y, 0);
      expect(fighter.position.z, 0);
      expect(fighter.state, FighterState.idle);
      expect(fighter.isBlocking, isFalse);
      expect(fighter.hitboxes, isEmpty);
    });
  });
}
