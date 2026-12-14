import '../models/arena_data.dart';

enum ArenaHazardPhase { disabled, warning, active, cooldown }

/// Deterministic stage-hazard loop. It is model/animation independent so
/// hazards remain playable while arena art and replacement fighter assets evolve.
class ArenaHazardController {
  final ArenaData arena;
  ArenaHazardPhase phase;
  double _remaining;
  int _cycle = 0;
  final Set<String> _hitFighters = <String>{};

  static const double warningDuration = 1.1;
  static const double activeDuration = 0.35;
  static const double cooldownDuration = 2.6;
  static const double dangerRadius = 1.7;
  static const double damage = 8;

  ArenaHazardController({required this.arena})
      : phase = arena.hasHazards
            ? ArenaHazardPhase.warning
            : ArenaHazardPhase.disabled,
        _remaining = arena.hasHazards ? warningDuration : double.infinity;

  double get remaining => _remaining;
  int get cycle => _cycle;
  double get dangerCenterX => _cycle.isEven ? -6.0 : 6.0;
  String get statusLabel => switch (phase) {
        ArenaHazardPhase.disabled => 'NO STAGE HAZARD',
        ArenaHazardPhase.warning => 'STAGE HAZARD INCOMING',
        ArenaHazardPhase.active => 'STAGE HAZARD ACTIVE',
        ArenaHazardPhase.cooldown => 'STAGE HAZARD CLEAR',
      };

  void update(double dt) {
    if (phase == ArenaHazardPhase.disabled || dt <= 0) return;
    _remaining -= dt;
    if (_remaining > 0) return;

    switch (phase) {
      case ArenaHazardPhase.warning:
        phase = ArenaHazardPhase.active;
        _remaining = activeDuration;
        break;
      case ArenaHazardPhase.active:
        phase = ArenaHazardPhase.cooldown;
        _remaining = cooldownDuration;
        break;
      case ArenaHazardPhase.cooldown:
        _cycle++;
        _hitFighters.clear();
        phase = ArenaHazardPhase.warning;
        _remaining = warningDuration;
        break;
      case ArenaHazardPhase.disabled:
        break;
    }
  }

  /// Returns true once per fighter per active pulse when they occupy the
  /// marked floor lane. Airborne fighters are filtered by the game controller.
  bool tryHit(String fighterId, double worldX) {
    if (phase != ArenaHazardPhase.active ||
        (worldX - dangerCenterX).abs() > dangerRadius ||
        _hitFighters.contains(fighterId)) {
      return false;
    }
    _hitFighters.add(fighterId);
    return true;
  }
}
