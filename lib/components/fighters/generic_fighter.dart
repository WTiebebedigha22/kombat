import 'dart:math' show sin;

import 'package:flame_3d/model.dart';
import 'package:flame_3d/parser.dart';
import 'package:vector_math/vector_math.dart';

import '../../models/character_data.dart';
import 'fighter_components.dart';
import 'fighter_state.dart';

/// Fighter visual adapter. It plays authored GLB clips when present and keeps
/// static prototypes usable with procedural idle motion until they are rigged.
class GenericFighter extends FighterComponent {
  double elapsedTime = 0;
  final CharacterData character;
  ModelComponent? _modelComponent;
  FighterState? _lastVisualState;
  String? _lastPlayedClip;

  GenericFighter({required super.side, required this.character});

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
    specialDamage = character.specialDamage;
    specialRange = character.specialRange;
    punchStartupMultiplier = character.punchStartupMultiplier;
    kickStartupMultiplier = character.kickStartupMultiplier;
    parryWindowDuration = character.parryWindow;
    counterDamage = character.counterDamage;
    final signatures = character.specialMoves.where((move) => move.isSpecial).toList();
    if (signatures.isNotEmpty) {
      final signature = signatures.first;
      specialDamage = signature.damage;
      specialRange = signature.range;
      specialMeterCost = signature.meterCost;
      specialStartupFrames = signature.startupFrames;
      specialActiveFrames = signature.activeFrames;
      specialRecoveryFrames = signature.recoveryFrames;
      specialHitboxHeight = signature.hitboxHeight;
      specialVerticalOffset = signature.verticalOffset;
      specialLaunches = signature.launches;
    }

    final model = await ModelParser.parse(character.modelPath);
    _modelComponent = ModelComponent(
      model: model,
      position: Vector3(0, 0, 0),
      scale: Vector3.all(2.0),
    );
    await add(_modelComponent!);
    _syncAnimation(force: true);
  }

  @override
  void update(double dt) {
    super.update(dt);
    elapsedTime += dt;
    if (state == FighterState.idle && _modelComponent?.animationNames.isEmpty != false) {
      position.y = 0.1 * sin(elapsedTime * 2);
    } else if (state != FighterState.jumping && state != FighterState.launched) {
      position.y = 0;
    }
    rotation.setEuler(0, facingRight ? 0 : 3.14159, 0);
    _syncAnimation();
  }

  void _syncAnimation({bool force = false}) {
    final component = _modelComponent;
    if (component == null || (!force && state == _lastVisualState)) return;
    _lastVisualState = state;

    final candidates = switch (state) {
      FighterState.idle => const ['idle', 'stand', 'breath'],
      FighterState.walking => const ['walk', 'run', 'move'],
      FighterState.punching => const ['punch', 'jab', 'attack'],
      FighterState.kicking => const ['kick', 'attack'],
      FighterState.special => const ['special', 'power', 'cast', 'attack'],
      FighterState.launching => const ['launcher', 'uppercut', 'attack'],
      FighterState.throwing => const ['throw', 'grapple', 'attack'],
      FighterState.launched => const ['launch', 'hit', 'hurt'],
      FighterState.recovering => const ['getup', 'recover', 'stand'],
      FighterState.blocking => const ['block', 'guard'],
      FighterState.parrying => const ['parry', 'counter', 'block'],
      FighterState.hit => const ['hit', 'hurt', 'damage'],
      FighterState.knockedDown => const ['knockdown', 'fall', 'death'],
      FighterState.jumping => const ['jump'],
    };

    final names = component.animationNames;
    for (final candidate in candidates) {
      final match = names.where(
        (name) => name.toLowerCase().contains(candidate),
      );
      if (match.isNotEmpty) {
        final clip = match.first;
        if (force || clip != _lastPlayedClip) {
          component.playAnimationByName(clip);
          _lastPlayedClip = clip;
        }
        return;
      }
    }
    _lastPlayedClip = null;
  }
}
