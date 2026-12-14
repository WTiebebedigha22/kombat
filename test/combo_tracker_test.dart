import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/systems/combo_tracker.dart';

void main() {
  group('ComboTracker', () {
    test('builds a chain and scales damage gradually', () {
      final combo = ComboTracker();

      expect(combo.registerHit(), 1.0);
      expect(combo.registerHit(), 1.08);
      expect(combo.registerHit(), closeTo(1.16, 0.000001));
      expect(combo.hits, 3);
      expect(combo.bestCombo, 3);
    });

    test('caps the combo damage bonus', () {
      final combo = ComboTracker();
      for (var i = 0; i < 12; i++) {
        combo.registerHit();
      }

      expect(combo.damageMultiplier, closeTo(1.4, 0.000001));
      expect(combo.bestCombo, 12);
    });

    test('expires a chain after the allowed gap', () {
      final combo = ComboTracker();
      combo.registerHit();
      combo.registerHit();

      combo.update(1.21);

      expect(combo.hits, 0);
      expect(combo.bestCombo, 2);
      expect(combo.registerHit(), 1.0);
    });

    test('preserves best combo when resetting the active chain', () {
      final combo = ComboTracker();
      combo.registerHit();
      combo.registerHit();
      combo.resetChain();

      expect(combo.hits, 0);
      expect(combo.bestCombo, 2);

      combo.resetSession();
      expect(combo.bestCombo, 0);
    });

    test('ignores non-positive elapsed time', () {
      final combo = ComboTracker();
      combo.registerHit();
      combo.update(-1);

      expect(combo.hits, 1);
    });
  });
}
