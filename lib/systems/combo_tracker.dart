import 'dart:math' as math;

/// Tracks consecutive landed hits and returns the damage multiplier for each.
///
/// A chain drops after [chainWindow] seconds without a confirmed hit. The
/// bonus is deliberately capped so long chains reward pressure without making
/// later hits disproportionately powerful.
class ComboTracker {
  final double chainWindow;
  final double bonusPerHit;
  final int maxBonusHits;

  int hits = 0;
  int bestCombo = 0;
  double _timeSinceHit = 0;

  ComboTracker({
    this.chainWindow = 1.2,
    this.bonusPerHit = 0.08,
    this.maxBonusHits = 5,
  }) {
    if (chainWindow <= 0 || bonusPerHit < 0 || maxBonusHits < 0) {
      throw ArgumentError('Combo configuration must be non-negative and valid.');
    }
  }

  double get damageMultiplier =>
      1.0 + math.min(math.max(hits - 1, 0), maxBonusHits).toDouble() * bonusPerHit;

  void update(double dt) {
    if (dt <= 0 || hits == 0) return;
    _timeSinceHit += dt;
    if (_timeSinceHit > chainWindow) resetChain();
  }

  /// Records a confirmed collision and returns the multiplier for that hit.
  double registerHit() {
    if (hits > 0 && _timeSinceHit > chainWindow) {
      resetChain();
    }
    hits++;
    if (hits > bestCombo) bestCombo = hits;
    _timeSinceHit = 0;
    return damageMultiplier;
  }

  /// Clears the active chain but preserves the session's best combo.
  void resetChain() {
    hits = 0;
    _timeSinceHit = 0;
  }

  void resetSession() {
    resetChain();
    bestCombo = 0;
  }
}
