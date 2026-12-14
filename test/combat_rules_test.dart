import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/systems/combat_rules.dart';

void main() {
  group('CombatRules', () {
    test('combo damage scales by 10 percent to a 45 percent floor', () {
      expect(CombatRules.scaleComboDamage(20, 0), 20);
      expect(CombatRules.scaleComboDamage(20, 1), 18);
      expect(CombatRules.scaleComboDamage(20, 3), 14);
      expect(CombatRules.scaleComboDamage(20, 20), 9);
    });

    test('throw attempts inside the tech window cancel each other', () {
      expect(CombatRules.isThrowTech(1.00, 1.11), isTrue);
      expect(CombatRules.isThrowTech(1.00, 1.13), isFalse);
    });

    test('air juggle accepts at most three airborne hits', () {
      final juggle = AirJuggleTracker();
      for (var i = 0; i < 3; i++) {
        expect(juggle.canAcceptHit(targetAirborne: true), isTrue);
        juggle.registerHit(targetAirborne: true);
      }
      expect(juggle.canAcceptHit(targetAirborne: true), isFalse);
      expect(juggle.canAcceptHit(targetAirborne: false), isTrue);
      expect(juggle.hits, 0);
    });

    test('launcher starts the juggle counter from the ground', () {
      final juggle = AirJuggleTracker();
      juggle.registerHit(targetAirborne: false, launches: true);
      expect(juggle.hits, 1);
    });
  });

  group('Character combo routes', () {
    test('every current roster fighter has at least one authored route', () {
      for (final id in ['horus', 'anubis', 'maasai-warrior', 'zulu-warrior', 'african-king', 'pharaoh']) {
        expect(characterComboRoutes[id], isNotEmpty);
      }
    });
  });
}
