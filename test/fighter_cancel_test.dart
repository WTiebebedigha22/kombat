import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/components/fighters/fighter_components.dart';
import 'package:kombat/components/fighters/fighter_state.dart';

void main() {
  group('Hit-confirm cancel windows', () {
    late FighterComponent fighter;

    setUp(() {
      fighter = FighterComponent(side: FighterSide.left);
    });

    test('allows a follow-up attack after an unblocked hit confirmation', () {
      fighter.performPunch();
      fighter.confirmAttackHit();

      expect(fighter.canCancelAttack, isTrue);

      fighter.performKick();

      expect(fighter.state, FighterState.kicking);
      expect(fighter.canCancelAttack, isFalse);
    });

    test('does not allow attack cancels without hit confirmation', () {
      fighter.performPunch();
      fighter.performKick();

      expect(fighter.state, FighterState.punching);
      expect(fighter.canCancelAttack, isFalse);
    });

    test('allows a special to cancel from a confirmed hit when meter is ready', () {
      fighter.gainMeter(100);
      fighter.performPunch();
      fighter.confirmAttackHit();

      expect(fighter.performSpecial(), isTrue);
      expect(fighter.state, FighterState.special);
    });
  });
}
