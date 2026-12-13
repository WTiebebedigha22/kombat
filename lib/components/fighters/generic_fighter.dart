import 'dart:math' show sin;

import 'package:flame_3d/model.dart';
import 'package:flame_3d/parser.dart';
import 'package:vector_math/vector_math.dart';

import '../../models/character_data.dart';
import 'fighter_components.dart';
import 'fighter_state.dart';

/// Fighter prototype with a real CC0 deity mesh.
/// The imported source models are static; combat animation rigging is a later stage.
class GenericFighter extends FighterComponent {
  double elapsedTime = 0;
  final CharacterData character;

  GenericFighter({required FighterSide side, required this.character}) : super(side: side);

  @override
  Future<void> onLoad() async {
    position = side == FighterSide.left ? Vector3(-3, 0, 0) : Vector3(3, 0, 0);
    scale = Vector3(0.5, 0.5, 0.5);
    facingRight = side == FighterSide.left;
    rotation.setEuler(0, facingRight ? 0 : 3.14159, 0);
    await super.onLoad();

    health = character.health;
    maxHealth = character.health;
    speed = character.speed;
    punchDamage = character.punchDamage;
    kickDamage = character.kickDamage;
    final model = await ModelParser.parse(character.modelPath);
    await add(ModelComponent(
      model: model,
      position: Vector3(0, 0, 0),
      scale: Vector3.all(2.0),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    elapsedTime += dt;
    if (state == FighterState.idle) {
      position.y = 0.1 * sin(elapsedTime * 2);
    }
    rotation.setEuler(0, facingRight ? 0 : 3.14159, 0);
  }
}
