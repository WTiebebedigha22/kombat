import 'package:flame_3d/camera.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flutter/material.dart' hide Colors;
import 'package:flutter/services.dart';
import '../components/fighters/generic_fighter.dart';
import '../components/fighters/fighter_state.dart';
import '../components/arena/arena_component.dart';
import '../models/game_mode.dart';
import '../models/arena_data.dart';
import '../models/character_data.dart';
import '../systems/combat_ai.dart';
import '../systems/input_handler.dart';
import 'match_manager.dart';

class KombatGame extends FlameGame3D<World3D, CameraComponent3D> {
  final GameRules rules;
  final String arenaId;
  final String player1CharacterId;
  final String player2CharacterId;
  late GenericFighter player1;
  late GenericFighter player2;
  late ArenaComponent arena;
  late MatchManager matchManager;
  late InputHandler inputHandler;
  CombatAi? cpu;

  KombatGame({GameMode mode = GameMode.versusCpu, AiDifficulty difficulty = AiDifficulty.adept, this.arenaId = 'ile-ife-courtyard', this.player1CharacterId = 'horus', this.player2CharacterId = 'anubis'})
      : rules = GameRules.forMode(mode, difficulty: difficulty);

  @override
  Future<void> onLoad() async {
    final selectedArena = arenas.firstWhere((item) => item.id == arenaId, orElse: () => arenas.first);
    arena = ArenaComponent(arena: selectedArena);
    await add(arena);
    final fighter1Data = characterRoster.firstWhere((character) => character.id == player1CharacterId, orElse: () => characterRoster.first);
    final fighter2Data = characterRoster.firstWhere((character) => character.id == player2CharacterId, orElse: () => characterRoster[1]);
    player1 = GenericFighter(side: FighterSide.left, character: fighter1Data);
    await add(player1);
    player2 = GenericFighter(side: FighterSide.right, character: fighter2Data);
    await add(player2);

    matchManager = MatchManager(fighter1: player1, fighter2: player2);
    matchManager.maxRounds = rules.roundsToWin * 2 - 1;
    await add(matchManager);

    inputHandler = InputHandler(player1: player1, player2: player2, player2Human: !rules.cpuControlledPlayerTwo);
    if (rules.cpuControlledPlayerTwo) {
      cpu = CombatAi(self: player2, opponent: player1, difficulty: rules.difficulty);
    }

    camera.position = Vector3(0, 4, 10);
    camera.target = Vector3(0, 1, 0);
    add(LightComponent.point(position: Vector3(10, 20, 10), color: const Color(0xFFFFFFFF), intensity: 1.2));
    add(LightComponent.point(position: Vector3(-10, 15, -5), color: const Color(0xFF90CAF9), intensity: 0.5));
    add(LightComponent.ambient(color: const Color(0xFFFFFFFF), intensity: 0.3));

    // A match previously remained in the ready state indefinitely.
    matchManager.startMatch();
  }

  @override
  void update(double dt) {
    super.update(dt);
    inputHandler.update(dt);
    if (matchManager.state == MatchState.fighting) {
      cpu?.update(dt);
    }
    // MatchManager is a child component and is updated by Flame exactly once.
    checkCollisions();
  }

  void checkCollisions() {
    for (final hitbox in player1.hitboxes) {
      final body = player2.bodyHitbox;
      if (hitbox.isActive && body != null && body.intersects(hitbox)) {
        player2.takeDamage(hitbox.damage);
        hitbox.deactivate();
      }
    }
    for (final hitbox in player2.hitboxes) {
      final body = player1.bodyHitbox;
      if (hitbox.isActive && body != null && body.intersects(hitbox)) {
        player1.takeDamage(hitbox.damage);
        hitbox.deactivate();
      }
    }
  }

  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    return inputHandler.onKeyEvent(event, keysPressed);
  }
}