import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/components/fighters/fighter_components.dart';
import 'package:kombat/components/fighters/fighter_state.dart';
import 'package:kombat/game/finisher_controller.dart';
import 'package:kombat/models/character_data.dart';
import 'package:kombat/systems/combat_rules.dart';

void main() {
  group('FinisherController', () {
    late FighterComponent attacker;
    late FighterComponent defender;
    late FinisherController controller;

    setUp(() {
      attacker = FighterComponent(side: FighterSide.left)..superMeter.add(100);
      defender = FighterComponent(side: FighterSide.right);
      controller = FinisherController();
    });

    test('requires critical opponent health, range and meter', () {
      expect(controller.canFinish(attacker, defender, distance: 2), isFalse);
      defender.health = 20;
      expect(controller.canFinish(attacker, defender, distance: 4), isFalse);
      attacker.superMeter.reset();
      expect(controller.canFinish(attacker, defender, distance: 2), isFalse);
    });

    test('starts a character-specific cinematic and spends meter', () {
      defender.health = 20;
      expect(controller.tryStart(
        attacker: attacker,
        defender: defender,
        characterId: 'horus',
        distance: 2,
      ), isTrue);
      expect(controller.definition?.name, 'Solar Ascension');
      expect(attacker.superMeter.value, 50);
      expect(controller.isActive, isTrue);
    });

    test('knockout is delayed until cinematic completion', () {
      defender.health = 20;
      controller.tryStart(
        attacker: attacker,
        defender: defender,
        characterId: 'anubis',
        distance: 2,
      );
      controller.update(1.0);
      expect(defender.health, 20);
      expect(controller.isActive, isTrue);
      controller.update(0.35);
      expect(defender.health, 0);
      expect(controller.state, FinisherState.spent);
    });

    test('can only be used once per round and resets between rounds', () {
      defender.health = 20;
      controller.tryStart(
        attacker: attacker,
        defender: defender,
        characterId: 'maasai-warrior',
        distance: 2,
      );
      controller.update(FinisherController.cinematicDuration);
      expect(controller.tryStart(
        attacker: attacker,
        defender: defender,
        characterId: 'maasai-warrior',
        distance: 2,
      ), isFalse);
      defender.resetForRound(x: 3);
      attacker.resetForRound(x: -3);
      attacker.superMeter.add(100);
      controller.resetForRound();
      expect(controller.state, FinisherState.ready);
    });

    test('all roster characters have distinct finisher identities', () {
      expect(finisherDefinitions.keys, containsAll([
        ...characterRoster.map((fighter) => fighter.id),
      ]));
      expect(finisherDefinitions.keys.toSet(), hasLength(characterRoster.length));
      expect(finisherDefinitions.values.map((item) => item.name).toSet(), hasLength(characterRoster.length));
    });
    test('every roster fighter has at least one authored combo route', () {
      expect(characterComboRoutes.keys.toSet(), containsAll(characterRoster.map((fighter) => fighter.id)));
      for (final fighter in characterRoster) {
        expect(characterComboRoutes[fighter.id], isNotEmpty, reason: fighter.name);
      }
    });
  });
}
