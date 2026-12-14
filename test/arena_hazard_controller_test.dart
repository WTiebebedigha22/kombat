import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/models/arena_data.dart';
import 'package:kombat/systems/arena_hazard_controller.dart';

void main() {
  group('Arena hazard controller', () {
    test('hazard-free arenas remain disabled', () {
      final arena = ArenaHazardController(arena: arenas.first);
      arena.update(10);
      expect(arena.phase, ArenaHazardPhase.disabled);
      expect(arena.tryHit('player1', -6), isFalse);
    });

    test('hazard arenas telegraph before activating', () {
      final arena = ArenaHazardController(
        arena: arenas.firstWhere((item) => item.hasHazards),
      );
      expect(arena.phase, ArenaHazardPhase.warning);
      expect(arena.tryHit('player1', arena.dangerCenterX), isFalse);
      arena.update(ArenaHazardController.warningDuration);
      expect(arena.phase, ArenaHazardPhase.active);
    });

    test('active pulse hits each fighter once inside the danger lane', () {
      final arena = ArenaHazardController(
        arena: arenas.firstWhere((item) => item.hasHazards),
      );
      arena.update(ArenaHazardController.warningDuration);
      final dangerX = arena.dangerCenterX;
      expect(arena.tryHit('player1', dangerX), isTrue);
      expect(arena.tryHit('player1', dangerX), isFalse);
      expect(arena.tryHit('player2', dangerX), isTrue);
      expect(arena.tryHit('player3', dangerX + 3), isFalse);
    });

    test('danger lane alternates after cooldown', () {
      final arena = ArenaHazardController(
        arena: arenas.firstWhere((item) => item.hasHazards),
      );
      final firstLane = arena.dangerCenterX;
      arena.update(ArenaHazardController.warningDuration);
      arena.update(ArenaHazardController.activeDuration);
      arena.update(ArenaHazardController.cooldownDuration);
      expect(arena.phase, ArenaHazardPhase.warning);
      expect(arena.dangerCenterX, -firstLane);
    });
  });
}
