import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/systems/opponent_pattern_model.dart';

void main() {
  group('OpponentPatternModel', () {
    test('ignores non-attack states', () {
      final model = OpponentPatternModel();
      model.record('idle');
      model.record('walking');
      expect(model.observations, 0);
      expect(model.recommendedResponse, isNull);
    });

    test('learns repeated quick attacks and recommends guarding', () {
      final model = OpponentPatternModel();
      model.record('punching');
      model.record('punching');
      expect(model.recommendedResponse, isNull);
      model.record('punching');
      expect(model.dominantMove, 'punching');
      expect(model.recommendedResponse, 'block');
    });

    test('learns repeated heavy attacks and recommends a parry', () {
      final model = OpponentPatternModel();
      model.record('kicking');
      model.record('special');
      model.record('special');
      model.record('special');
      expect(model.recommendedResponse, 'parry');
    });

    test('resets learned behaviour between matches', () {
      final model = OpponentPatternModel();
      for (var i = 0; i < 4; i++) {
        model.record('punching');
      }
      model.reset();
      expect(model.observations, 0);
      expect(model.dominantMove, isNull);
      expect(model.recommendedResponse, isNull);
    });
  });
}
