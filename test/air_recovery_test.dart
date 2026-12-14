import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/components/fighters/fighter_components.dart';
import 'package:kombat/components/fighters/fighter_state.dart';

void main() {
  group('Air recovery tech', () {
    test('recovers during the early launch window and lands safely', () {
      final fighter = FighterComponent(side: FighterSide.left);
      fighter.takeDamage(12, launch: true);

      expect(fighter.canAirRecover, isTrue);
      expect(fighter.performAirRecovery(), isTrue);
      expect(fighter.state, FighterState.recovering);
      expect(fighter.position.y, 0);
      expect(fighter.isAirRecovering, isTrue);
    });

    test('can only be used once for a single launch', () {
      final fighter = FighterComponent(side: FighterSide.right);
      fighter.takeDamage(12, launch: true);

      expect(fighter.performAirRecovery(), isTrue);
      expect(fighter.performAirRecovery(), isFalse);
    });

    test('normal launch remains available when the recovery window expires', () {
      final fighter = FighterComponent(side: FighterSide.left);
      fighter.takeDamage(12, launch: true);
      fighter.update(0.50);

      expect(fighter.state, FighterState.launched);
      expect(fighter.canAirRecover, isFalse);
      expect(fighter.performAirRecovery(), isFalse);
    });

    test('a new launch grants a fresh recovery opportunity', () {
      final fighter = FighterComponent(side: FighterSide.left);
      fighter.takeDamage(12, launch: true);
      expect(fighter.performAirRecovery(), isTrue);

      fighter.takeDamage(12, launch: true);
      expect(fighter.canAirRecover, isTrue);
      expect(fighter.performAirRecovery(), isTrue);
    });
  });
}
