import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/systems/super_meter.dart';

void main() {
  group('SuperMeter', () {
    test('starts empty and exposes a normalized fraction', () {
      final meter = SuperMeter();
      expect(meter.value, 0);
      expect(meter.fraction, 0);
    });

    test('adds meter without exceeding its maximum', () {
      final meter = SuperMeter();
      meter.add(65);
      meter.add(80);
      expect(meter.value, 100);
      expect(meter.fraction, 1);
    });

    test('spends only when the full cost is available', () {
      final meter = SuperMeter(initialValue: 60);
      expect(meter.spend(70), isFalse);
      expect(meter.value, 60);
      expect(meter.spend(50), isTrue);
      expect(meter.value, 10);
    });

    test('ignores negative gains and resets cleanly', () {
      final meter = SuperMeter(initialValue: 40);
      meter.add(-20);
      expect(meter.value, 40);
      meter.reset();
      expect(meter.value, 0);
    });
  });
}
