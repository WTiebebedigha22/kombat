import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/systems/combo_tracker.dart';

void main() {
  group('ComboTracker', () {
    test('counts consecutive hits and accumulates damage', () {
      final combo = ComboTracker();

      combo.registerHit(12);
      combo.registerHit(18);

      expect(combo.hits, 2);
      expect(combo.damage, 30);
      expect(combo.bestCombo, 2);
      expect(combo.isActive, isTrue);
    });

    test('keeps a combo alive while hits arrive inside the window', () {
      final combo = ComboTracker(comboWindow: 1);

      combo.registerHit(10);
      combo.update(0.7);
      combo.registerHit(15);

      expect(combo.hits, 2);
      expect(combo.damage, 25);
      expect(combo.remaining, 1);
    });

    test('expires the active combo but preserves the best combo', () {
      final combo = ComboTracker(comboWindow: 0.5);

      combo.registerHit(10);
      combo.registerHit(10);
      combo.update(0.5);

      expect(combo.isActive, isFalse);
      expect(combo.hits, 0);
      expect(combo.damage, 0);
      expect(combo.bestCombo, 2);
    });

    test('starts a new combo after the previous window expires', () {
      final combo = ComboTracker(comboWindow: 0.5);

      combo.registerHit(10);
      combo.update(0.5);
      combo.registerHit(7);

      expect(combo.hits, 1);
      expect(combo.damage, 7);
      expect(combo.bestCombo, 1);
    });

    test('ignores zero and negative damage', () {
      final combo = ComboTracker();

      combo.registerHit(0);
      combo.registerHit(-5);

      expect(combo.hits, 0);
      expect(combo.isActive, isFalse);
    });
  });
}
