/// Tracks repeated opponent attack choices and exposes a conservative counter hint.
class OpponentPatternModel {
  final Map<String, int> _counts = <String, int>{};
  String? _dominantMove;
  int _total = 0;

  int get observations => _total;
  String? get dominantMove => _dominantMove;
  int get dominantCount => _dominantMove == null ? 0 : (_counts[_dominantMove] ?? 0);

  double get repetitionPressure =>
      _total == 0 ? 0 : dominantCount / _total;

  /// Records one observed attack transition, not every frame spent attacking.
  void record(String move) {
    if (!const {'punching', 'kicking', 'special'}.contains(move)) return;
    _counts[move] = (_counts[move] ?? 0) + 1;
    _total++;
    _dominantMove = _counts.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    ).key;
  }

  /// Repeated heavy attacks are met with a timed parry; repeated quick attacks
  /// encourage a safer guard. The AI still has to pass its reaction roll.
  String? get recommendedResponse {
    if (dominantCount < 3 || repetitionPressure < 0.55) return null;
    return _dominantMove == 'kicking' || _dominantMove == 'special'
        ? 'parry'
        : 'block';
  }

  void reset() {
    _counts.clear();
    _dominantMove = null;
    _total = 0;
  }
}
