import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/components/fighters/fighter_components.dart';
import 'package:kombat/components/fighters/fighter_state.dart';

void main() {
  group('Practice dummy damage settings', () {
    late FighterComponent dummy;

    setUp(() {
      dummy = FighterComponent(side: FighterSide.right);
    });

    test('infinite health preserves health while recording damage', () {
      dummy.infiniteHealth = true;
      dummy.takeDamage(20);

      expect(dummy.health, 100);
      expect(dummy.lastDamageTaken, 20);
    });

    test('damage scaling changes applied training damage', () {
      dummy.incomingDamageMultiplier = 1.5;
      dummy.takeDamage(20);

      expect(dummy.health, 70);
      expect(dummy.lastDamageTaken, 30);
    });

    test('guard reduces recorded damage and infinite health still works', () {
      dummy.infiniteHealth = true;
      dummy.incomingDamageMultiplier = 2;
      dummy.block();
      dummy.takeDamage(20);

      expect(dummy.health, 100);
      expect(dummy.lastDamageTaken, 8);
    });

    test('round reset clears last-hit damage but keeps training settings', () {
      dummy.infiniteHealth = true;
      dummy.incomingDamageMultiplier = 1.25;
      dummy.takeDamage(10);
      dummy.resetForRound(x: 3);

      expect(dummy.health, 100);
      expect(dummy.lastDamageTaken, 0);
      expect(dummy.infiniteHealth, isTrue);
      expect(dummy.incomingDamageMultiplier, 1.25);
    });
  });
}