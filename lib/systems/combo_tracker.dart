/// Tracks consecutive Player 1 hits inside a short juggle/pressure window.
class ComboTracker {
  static const double defaultWindow = 1.15;

  final double comboWindow;
  int hits = 0;
  int bestCombo = 0;
  double damage = 0;
  double remaining = 0;

  ComboTracker({this.comboWindow = defaultWindow});

  bool get isActive => hits > 0 && remaining > 0;
  double get progress => comboWindow <= 0 ? 0 : (remaining / comboWindow).clamp(0.0, 1.0).toDouble();

  void registerHit(double dealtDamage) {
    if (dealtDamage <= 0) return;
    if (!isActive) {
      hits = 0;
      damage = 0;
    }
    hits++;
    damage += dealtDamage;
    if (hits > bestCombo) bestCombo = hits;
    remaining = comboWindow;
  }

  void update(double dt) {
    if (!isActive || dt <= 0) return;
    remaining = (remaining - dt).clamp(0.0, comboWindow).toDouble();
    if (remaining == 0) resetCurrent();
  }

  void resetCurrent() {
    hits = 0;
    damage = 0;
    remaining = 0;
  }

  void reset() {
    resetCurrent();
    bestCombo = 0;
  }
}
