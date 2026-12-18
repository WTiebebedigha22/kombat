import '../components/fighters/fighter_components.dart';

class FinisherDefinition {
  final String name;
  final String flourish;
  const FinisherDefinition(this.name, this.flourish);
}

const finisherDefinitions = <String, FinisherDefinition>{
  'horus': FinisherDefinition('Solar Ascension', 'A blinding falcon-wing arc seals the duel.'),
  'anubis': FinisherDefinition('Judgment of the Duat', 'A spectral scale strike delivers the final verdict.'),
  'maasai-warrior': FinisherDefinition('Rift of the Red Earth', 'A precise spear flourish closes the distance.'),
  'zulu-warrior': FinisherDefinition('Thunder of the Shield', 'A rhythmic shield-breaker ends the contest.'),
  'african-king': FinisherDefinition('Decree of the Crown', 'A sweeping royal staff flourish claims the arena.'),
  'pharaoh': FinisherDefinition('Eclipse of the Sun', 'A radiant solar seal brings the match to its close.'),
  'sango': FinisherDefinition('Thunderstone Verdict', 'A thunderous royal strike closes the contest.'),
  'oshun': FinisherDefinition('River of Gold', 'A flowing arc of water and light ends the duel.'),
  'oya': FinisherDefinition('Tempest Crossing', 'A storm-wind flourish sweeps through the arena.'),
  'anansi': FinisherDefinition('The Last Thread', 'A clever final feint turns the opponent’s momentum against them.'),
  'mami-wata': FinisherDefinition('Tide of the Deep', 'A ceremonial wave carries the final blow across the arena.'),
  'nana-buluku': FinisherDefinition('First Dawn', 'A primordial pulse brings the battle to its close.'),
  'yemoja': FinisherDefinition('Mother of the Deep', 'A protective tide rises and carries the final strike through the arena.'),
  'queen-amina': FinisherDefinition('Zazzau Sovereign', 'A precise royal spear sequence ends with an unshakable shield advance.'),
  'amanirenas': FinisherDefinition('Kandake Unbroken', 'A perfectly timed counter turns the opponent’s force into the final verdict.'),
  'mansa-musa': FinisherDefinition('Golden Empire', 'A sweeping golden staff flourish brings the contest to a commanding close.'),
};

enum FinisherState { ready, cinematic, spent }

/// Deterministic, model-independent finisher timing and eligibility.
class FinisherController {
  static const double healthThreshold = 0.20;
  static const double meterCost = 50;
  static const double cinematicDuration = 1.35;

  FinisherState state = FinisherState.ready;
  double elapsed = 0;
  FighterComponent? _defender;
  FinisherDefinition? definition;

  bool get isActive => state == FinisherState.cinematic;
  double get progress =>
      (elapsed / cinematicDuration).clamp(0.0, 1.0).toDouble();
  String get statusLabel => isActive
      ? 'FINISHER  •  ${definition?.name ?? 'ANCESTOR’S WRATH'}'
      : '';

  bool canFinish(FighterComponent attacker, FighterComponent defender,
      {required double distance}) {
    return state == FinisherState.ready &&
        attacker.health > 0 &&
        defender.health > 0 &&
        defender.maxHealth > 0 &&
        defender.health / defender.maxHealth <= healthThreshold &&
        distance <= 3.2 &&
        attacker.superMeter.value >= meterCost;
  }

  bool tryStart({
    required FighterComponent attacker,
    required FighterComponent defender,
    required String characterId,
    required double distance,
  }) {
    if (!canFinish(attacker, defender, distance: distance) ||
        !attacker.superMeter.spend(meterCost)) {
      return false;
    }
    _defender = defender;
    definition = finisherDefinitions[characterId] ??
        const FinisherDefinition('Ancestor’s Wrath', 'A final ancestral flourish.');
    elapsed = 0;
    state = FinisherState.cinematic;
    return true;
  }

  /// Completes the cinematic with a non-graphic, deterministic knockout.
  void update(double dt) {
    if (!isActive || dt <= 0) return;
    elapsed = (elapsed + dt).clamp(0.0, cinematicDuration).toDouble();
    if (elapsed < cinematicDuration) return;
    final defender = _defender;
    if (defender != null && defender.health > 0) {
      defender.unblock();
      defender.takeDamage(defender.health + 1);
    }
    state = FinisherState.spent;
    _defender = null;
  }

  void resetForRound() {
    state = FinisherState.ready;
    elapsed = 0;
    _defender = null;
    definition = null;
  }
}
