/// Deterministic super meter shared by human and CPU fighters.
class SuperMeter {
  final double maximum;
  double value;

  SuperMeter({this.maximum = 100, double initialValue = 0})
      : value = initialValue.clamp(0.0, maximum);

  double get fraction => maximum <= 0 ? 0 : value / maximum;
  bool canSpend(double amount) => amount >= 0 && value >= amount;

  bool spend(double amount) {
    if (!canSpend(amount)) return false;
    value = (value - amount).clamp(0.0, maximum);
    return true;
  }

  void add(double amount) {
    if (amount <= 0) return;
    value = (value + amount).clamp(0.0, maximum);
  }

  void reset() => value = 0;
}
