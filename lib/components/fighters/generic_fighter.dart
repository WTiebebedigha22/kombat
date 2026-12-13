import 'dart:math' show sin;
import 'package:vector_math/vector_math.dart';
import 'fighter_components.dart';
import 'fighter_state.dart';

class GenericFighter extends FighterComponent {
  double elapsedTime = 0;
  GenericFighter({required super.side});

  @override
  Future<void> onLoad() async {
    position = side == FighterSide.left ? Vector3(-3, 0, 0) : Vector3(3, 0, 0);
    scale = Vector3(0.5, 0.5, 0.5);
    facingRight = side == FighterSide.left;
    rotation.setEuler(0, facingRight ? 0 : 3.14159, 0);
    await super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);
    elapsedTime += dt;
    if (state == FighterState.idle) {
      position.y = 0.1 * sin(elapsedTime * 2);
    }
    // Facing is dynamic: CPU and human movement may turn either fighter.
    rotation.setEuler(0, facingRight ? 0 : 3.14159, 0);
  }
}