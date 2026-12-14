/// Shared competitive-combat rules. Kept independent of models and animation clips.
class CombatRules {
  static const double throwTechWindow = 0.12;
  static const int maxAirJuggleHits = 3;
  static const double minimumComboDamageScale = 0.45;
  static const double comboDamageStep = 0.10;

  /// First hit is full strength; each follow-up loses 10%, down to 45%.
  static double comboDamageScale(int priorHits) {
    if (priorHits <= 0) return 1;
    final scale = 1 - (priorHits * comboDamageStep);
    return scale.clamp(minimumComboDamageScale, 1.0).toDouble();
  }

  static double scaleComboDamage(double baseDamage, int priorHits) {
    if (baseDamage <= 0) return 0;
    return baseDamage * comboDamageScale(priorHits);
  }

  static bool isThrowTech(double firstAttemptSeconds, double secondAttemptSeconds) =>
      (firstAttemptSeconds - secondAttemptSeconds).abs() <= throwTechWindow;
}

/// Limits repeated hits while a fighter is airborne, preventing infinite juggles.
class AirJuggleTracker {
  final int maxHits;
  int hits = 0;

  AirJuggleTracker({this.maxHits = CombatRules.maxAirJuggleHits});

  bool canAcceptHit({required bool targetAirborne}) {
    if (!targetAirborne) {
      reset();
      return true;
    }
    return hits < maxHits;
  }

  void registerHit({required bool targetAirborne, bool launches = false}) {
    if (!targetAirborne && !launches) {
      reset();
      return;
    }
    hits++;
  }

  void reset() => hits = 0;
}

/// Small, authored routes are keyed by stable character IDs, not model assets.
class CharacterComboRoute {
  final String name;
  final List<String> inputs;
  final String note;

  const CharacterComboRoute({
    required this.name,
    required this.inputs,
    required this.note,
  });
}

const Map<String, List<CharacterComboRoute>> characterComboRoutes = {
  'horus': [
    CharacterComboRoute(name: 'Skyline', inputs: ['PUNCH', 'KICK', 'LAUNCHER', 'SPECIAL'], note: 'Fast confirm into an aerial launch.'),
    CharacterComboRoute(name: 'Falcon Drop', inputs: ['KICK', 'LAUNCHER', 'PUNCH'], note: 'Use the launcher near the corner.'),
  ],
  'anubis': [
    CharacterComboRoute(name: 'Judgment', inputs: ['PUNCH', 'PUNCH', 'KICK', 'SPECIAL'], note: 'Close-range pressure into heavy damage.'),
    CharacterComboRoute(name: 'Grave Rise', inputs: ['KICK', 'LAUNCHER', 'SPECIAL'], note: 'A slower route with a strong ender.'),
  ],
  'maasai-warrior': [
    CharacterComboRoute(name: 'Spear Line', inputs: ['PUNCH', 'KICK', 'SPECIAL'], note: 'Use reach to confirm safely.'),
    CharacterComboRoute(name: 'Rift Lift', inputs: ['LAUNCHER', 'KICK', 'SPECIAL'], note: 'Convert a launch into a ranged ender.'),
  ],
  'zulu-warrior': [
    CharacterComboRoute(name: 'Shield Advance', inputs: ['PUNCH', 'KICK', 'LAUNCHER'], note: 'Build pressure before the launch.'),
    CharacterComboRoute(name: "Warrior's Answer", inputs: ['KICK', 'SPECIAL'], note: 'A compact, high-damage punish.'),
  ],
  'african-king': [
    CharacterComboRoute(name: 'Royal Sequence', inputs: ['PUNCH', 'PUNCH', 'KICK', 'SPECIAL'], note: 'Balanced confirm into Royal Decree.'),
  ],
  'pharaoh': [
    CharacterComboRoute(name: 'Sun Court', inputs: ['KICK', 'LAUNCHER', 'SPECIAL'], note: 'Heavy launch into a solar ender.'),
  ],
};
