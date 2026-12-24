import 'dart:async';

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
import '../models/story_campaign.dart';
import '../models/boss_challenge.dart';
import '../systems/combat_ai.dart';
import '../systems/input_handler.dart';
import '../systems/combo_tracker.dart';
import '../systems/combat_rules.dart';
import '../systems/arena_hazard_controller.dart';
import 'match_manager.dart';
import 'arena_stage.dart';
import 'arena_loader.dart';
import 'finisher_controller.dart';
import 'mode_progression.dart';
import 'story_progress_store.dart';
import 'tournament_progress_store.dart';
import '../systems/kombat_audio_manager.dart';

enum PracticeDummyGuardMode { passive, alwaysGuard, timedGuard }

class KombatGame extends FlameGame3D<World3D, CameraComponent3D> {
  final GameRules rules;
  final String arenaId;
  final String player1CharacterId;
  final String player2CharacterId;
  final int storyStartIndex;
  final int tournamentSize;
  final int tournamentStartIndex;
  final int bossStartIndex;
  late GenericFighter player1;
  late GenericFighter player2;
  late ArenaComponent arena;
  late ArenaHazardController arenaHazards;
  ArenaLoader? arenaLoader;
  bool _hasProceduralArena = false;
  late MatchManager matchManager;
  late InputHandler inputHandler;
  late ModeProgression modeProgression;
  CombatAi? cpu;
  final FinisherController finisher = FinisherController();
  final KombatAudioManager audio = KombatAudioManager();
  bool _handlingMatchEnd = false;
  bool _inputHandlerInitialized = false;
  final ValueNotifier<String> gamepadStatus = ValueNotifier('SEARCHING FOR CONTROLLERS');
  final ValueNotifier<String?> storyEnding = ValueNotifier(null);
  final ValueNotifier<StoryChapter?> storyChapterIntro = ValueNotifier(null);
  final ValueNotifier<StoryChapter?> storyChapterVictory = ValueNotifier(null);
  final ValueNotifier<bool> storyFailed = ValueNotifier(false);
  final StoryProgressStore storyProgressStore = StoryProgressStore();
  final TournamentProgressStore tournamentProgressStore = TournamentProgressStore();
  final BossChallengeProgressStore bossProgressStore = BossChallengeProgressStore();
  final ValueNotifier<String> bossRoundLabel = ValueNotifier('BOSS CHALLENGE');
  final ValueNotifier<String?> bossResult = ValueNotifier(null);
  final ValueNotifier<String> tournamentRoundLabel = ValueNotifier('TOURNAMENT');
  final ValueNotifier<String?> tournamentResult = ValueNotifier(null);
  bool _finisherCameraActive = false;
  int _observedMatchRound = 1;
  double practiceDamageDealt = 0;
  int practiceHitsLanded = 0;
  int practiceThrowsLanded = 0;
  bool showHitboxes = false;
  bool showFrameData = false;
  PracticeDummyGuardMode dummyGuardMode = PracticeDummyGuardMode.passive;
  bool dummyInfiniteHealth = false;
  double practiceDamageScale = 1.0;
  double _dummyGuardElapsed = 0;
  final ComboTracker player1Combo = ComboTracker();
  final ComboTracker player2Combo = ComboTracker();
  final AirJuggleTracker player1Juggle = AirJuggleTracker();
  final AirJuggleTracker player2Juggle = AirJuggleTracker();

  KombatGame({
    GameMode mode = GameMode.versusCpu,
    AiDifficulty difficulty = AiDifficulty.adept,
    this.arenaId = 'ile-ife-courtyard',
    this.player1CharacterId = 'horus',
    this.player2CharacterId = 'anubis',
    this.storyStartIndex = 0,
    this.tournamentSize = 8,
    this.tournamentStartIndex = 0,
    this.bossStartIndex = 0,
  }) : rules = GameRules.forMode(mode, difficulty: difficulty);

  final ValueNotifier<double> loadProgress = ValueNotifier<double>(0.04);

  @override
  Future<void> onLoad() async {
    final initialArenaId = rules.mode == GameMode.bossChallenge
        ? BossChallenge.encounterAt(bossStartIndex).arenaId
        : arenaId;
    final selectedArena = arenas.firstWhere(
      (item) => item.id == initialArenaId,
      orElse: () => arenas.first,
    );
    arena = ArenaComponent(arena: selectedArena);
    arenaHazards = ArenaHazardController(arena: selectedArena);
    await add(arena);
    if (selectedArena.environment.startsWith('procedural_')) {
      final stageName = selectedArena.environment.substring('procedural_'.length);
      final stageId = ArenaId.values.firstWhere((item) => item.name == stageName);
      arenaLoader = ArenaLoader();
      await arenaLoader!.load(world, stageId);
      _hasProceduralArena = true;
    }
    loadProgress.value = 0.22;

    final isLadderMode = rules.mode == GameMode.story ||
        rules.mode == GameMode.arcade ||
        rules.mode == GameMode.tournament ||
        rules.mode == GameMode.bossChallenge ||
        rules.mode == GameMode.survival ||
        rules.mode == GameMode.timeAttack;
    final opponents = rules.mode == GameMode.story
        ? StoryCampaign.opponentIdsFor(player1CharacterId)
        : rules.mode == GameMode.bossChallenge
        ? BossChallenge.opponentIds
        : rules.mode == GameMode.tournament
        ? TournamentBracket.opponentsFor(
            rosterIds: characterRoster.map((character) => character.id).toList(),
            championId: player1CharacterId,
            size: tournamentSize,
          )
        : isLadderMode
        ? characterRoster
            .where((character) => character.id != player1CharacterId)
            .map((character) => character.id)
            .toList()
        : [player2CharacterId];
    modeProgression = ModeProgression(
      mode: rules.mode,
      opponentIds: opponents,
      timeLimit: rules.timeLimit ?? const Duration(seconds: 99),
      startingOpponentIndex: rules.mode == GameMode.story
          ? storyStartIndex
          : rules.mode == GameMode.tournament ? tournamentStartIndex
          : rules.mode == GameMode.bossChallenge ? bossStartIndex : 0,
    );
    if (rules.mode == GameMode.bossChallenge) {
      final encounter = BossChallenge.encounterAt(bossStartIndex);
      bossRoundLabel.value = encounter.title;
      await bossProgressStore.save(BossChallengeProgress(
        championId: player1CharacterId, arenaId: arena.arena.id,
        difficulty: rules.difficulty.name, nextBossIndex: bossStartIndex,
        victories: bossStartIndex,
      ));
    }
    if (rules.mode == GameMode.tournament) {
      tournamentRoundLabel.value = TournamentBracket.roundName(tournamentSize, tournamentStartIndex);
      await tournamentProgressStore.save(TournamentProgress(
        championId: player1CharacterId,
        arenaId: arenaId,
        difficulty: rules.difficulty.name,
        size: tournamentSize,
        nextMatchIndex: tournamentStartIndex,
        victories: tournamentStartIndex,
      ));
    }
    if (rules.mode == GameMode.story) {
      await storyProgressStore.save(StoryProgress(
        protagonistId: player1CharacterId,
        arenaId: arenaId,
        difficulty: rules.difficulty.name,
        nextChapterIndex: storyStartIndex,
        victories: storyStartIndex,
      ));
    }

    final fighter1Data = characterRoster.firstWhere(
      (character) => character.id == player1CharacterId,
      orElse: () => characterRoster.first,
    );
    final fighter2Data = characterRoster.firstWhere(
      (character) => character.id == modeProgression.currentOpponentId,
      orElse: () => characterRoster[1],
    );
    player1 = GenericFighter(side: FighterSide.left, character: fighter1Data);
    await add(player1);
    loadProgress.value = 0.48;
    final initialOpponent = rules.mode == GameMode.bossChallenge
        ? BossChallenge.empoweredFighter(fighter2Data, bossStartIndex)
        : fighter2Data;
    player2 = GenericFighter(side: FighterSide.right, character: initialOpponent);
    await add(player2);
    loadProgress.value = 0.68;
    player2.infiniteHealth = rules.mode == GameMode.practice && dummyInfiniteHealth;
    player2.incomingDamageMultiplier = practiceDamageScale;

    matchManager = MatchManager(fighter1: player1, fighter2: player2);
    matchManager.maxRounds = rules.roundsToWin * 2 - 1;
    await add(matchManager);

    inputHandler = InputHandler(
      player1: player1,
      player2: player2,
      player2Human: !rules.cpuControlledPlayerTwo && rules.mode != GameMode.practice,
      onThrowLanded: recordPracticeThrow,
      onGamepadStatus: (status) => gamepadStatus.value = status,
      onFinisher: (side) => tryFinisher(side),
      onAirRecovery: (side) {
        if (side == FighterSide.left) {
          player1Juggle.reset();
          player1Combo.resetCurrent();
        } else {
          player2Juggle.reset();
          player2Combo.resetCurrent();
        }
      },
    );
    _inputHandlerInitialized = true;
    await inputHandler.initializeGamepads();
    loadProgress.value = 0.84;
    if (rules.cpuControlledPlayerTwo) {
      cpu = CombatAi(
        self: player2,
        opponent: player1,
        difficulty: rules.difficulty,
      );
    }

    camera.position = Vector3(0, 4, 10);
    camera.target = Vector3(0, 1, 0);
    if (!_hasProceduralArena) {
    add(LightComponent.point(
      position: Vector3(10, 20, 10),
      color: const Color(0xFFFFFFFF),
      intensity: 1.2,
    ));
    add(LightComponent.point(
      position: Vector3(-10, 15, -5),
      color: const Color(0xFF90CAF9),
      intensity: 0.5,
    ));
    add(LightComponent.ambient(
      color: const Color(0xFFFFFFFF),
      intensity: 0.3,
    ));
    }

    modeProgression.start();
    loadProgress.value = 1.0;
    unawaited(audio.startMusic());
    if (rules.mode == GameMode.story) {
      storyChapterIntro.value = StoryCampaign.chaptersFor(player1CharacterId)[storyStartIndex];
    } else {
      matchManager.startMatch();
    }
  }

  @override
  void onRemove() {
    if (_inputHandlerInitialized) {
      unawaited(inputHandler.dispose());
    }
    unawaited(audio.dispose());
    final activeArenaLoader = arenaLoader;
    if (activeArenaLoader != null) unawaited(activeArenaLoader.dispose());
    gamepadStatus.dispose();
    loadProgress.dispose();
    storyEnding.dispose();
    storyChapterIntro.dispose();
    storyChapterVictory.dispose();
    storyFailed.dispose();
    tournamentRoundLabel.dispose();
    tournamentResult.dispose();
    bossRoundLabel.dispose();
    bossResult.dispose();
    super.onRemove();
  }

  void continueStoryChapterIntro() {
    if (storyChapterIntro.value == null ||
        (matchManager.state != MatchState.ready && matchManager.state != MatchState.matchEnd)) return;
    storyChapterIntro.value = null;
    matchManager.startMatch();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final wasFinisherActive = finisher.isActive;
    finisher.update(dt);
    if (wasFinisherActive && !finisher.isActive && _finisherCameraActive) {
      camera.position = Vector3(0, 4, 10);
      camera.target = Vector3(0, 1, 0);
      _finisherCameraActive = false;
    }
    if (matchManager.round != _observedMatchRound) {
      _observedMatchRound = matchManager.round;
      finisher.resetForRound();
    }
    player1Combo.update(dt);
    player2Combo.update(dt);
    if (matchManager.state == MatchState.fighting && !finisher.isActive &&
        finisher.state != FinisherState.spent) {
      modeProgression.update(
        Duration(microseconds: (dt * Duration.microsecondsPerSecond).round()),
      );
      inputHandler.update(dt);
      arenaHazards.update(dt);
      _applyArenaHazards();
      if (rules.mode == GameMode.practice) _updatePracticeDummy(dt);
      cpu?.update(dt);
      if (modeProgression.status == ModeSessionStatus.failed &&
          rules.mode == GameMode.timeAttack) {
        matchManager.state = MatchState.matchEnd;
      }
    }

    if (!finisher.isActive && finisher.state != FinisherState.spent) {
      checkCollisions();
    }
    if (matchManager.state == MatchState.matchEnd && !_handlingMatchEnd) {
      unawaited(_handleMatchEnd());
    }
  }

  Future<void> _handleMatchEnd() async {
    _handlingMatchEnd = true;
    unawaited(audio.play(
      matchManager.player1Wins > matchManager.player2Wins ? 'victory' : 'defeat',
      volume: 0.55,
    ));
    player1Combo.resetCurrent();
    player2Combo.resetCurrent();
    player1Juggle.reset();
    player2Juggle.reset();
    try {
      if (rules.mode == GameMode.practice) {
        player1.resetForRound(x: -3);
        player2.resetForRound(x: 3);
        finisher.resetForRound();
        matchManager.startMatch();
        return;
      }
      final playerWon = matchManager.player1Wins > matchManager.player2Wins;
      if (modeProgression.status == ModeSessionStatus.active) {
        modeProgression.completeRound(playerWon: playerWon);
      }
      if (rules.mode == GameMode.story && playerWon) {
        final chapterIndex = storyStartIndex + modeProgression.roundsWon - 1;
        final chapters = StoryCampaign.chaptersFor(player1CharacterId);
        if (chapterIndex >= 0 && chapterIndex < chapters.length) {
          storyChapterVictory.value = chapters[chapterIndex];
        }
      }
      if (rules.mode == GameMode.bossChallenge) {
        final completed = modeProgression.status == ModeSessionStatus.completed;
        final failed = modeProgression.status == ModeSessionStatus.failed;
        if (completed) bossResult.value = 'CHAMPION';
        if (failed) bossResult.value = 'DEFEATED';
        await bossProgressStore.save(BossChallengeProgress(
          championId: player1CharacterId, arenaId: arena.arena.id,
          difficulty: rules.difficulty.name,
          nextBossIndex: modeProgression.opponentIndex.clamp(0, BossChallenge.encounters.length - 1),
          victories: bossStartIndex + modeProgression.roundsWon,
          failed: failed, completed: completed,
        ));
      }
      if (rules.mode == GameMode.tournament) {
        final completed = modeProgression.status == ModeSessionStatus.completed;
        final failed = modeProgression.status == ModeSessionStatus.failed;
        if (completed) tournamentResult.value = 'CHAMPION';
        if (failed) tournamentResult.value = 'ELIMINATED';
        await tournamentProgressStore.save(TournamentProgress(
          championId: player1CharacterId,
          arenaId: arenaId,
          difficulty: rules.difficulty.name,
          size: tournamentSize,
          nextMatchIndex: modeProgression.opponentIndex.clamp(0, tournamentSize - 2),
          victories: tournamentStartIndex + modeProgression.roundsWon,
          failed: failed,
          completed: completed,
        ));
      }
      if (rules.mode == GameMode.story) {
        final completed = modeProgression.status == ModeSessionStatus.completed;
        final failed = modeProgression.status == ModeSessionStatus.failed;
        final ending = completed ? StoryCampaign.endingFor(player1CharacterId) : null;
        if (completed) storyEnding.value = ending;
        if (failed) storyFailed.value = true;
        await storyProgressStore.save(StoryProgress(
          protagonistId: player1CharacterId,
          arenaId: arenaId,
          difficulty: rules.difficulty.name,
          nextChapterIndex: modeProgression.opponentIndex,
          victories: storyStartIndex + modeProgression.roundsWon,
          failed: failed,
          completed: completed,
          ending: ending,
        ));
      }
      if (modeProgression.status != ModeSessionStatus.active) {
        if (rules.mode == GameMode.story || rules.mode == GameMode.tournament) matchManager.state = MatchState.ready;
        return;
      }

      finisher.resetForRound();
      if (rules.mode == GameMode.bossChallenge) {
        final nextEncounter = BossChallenge.encounterAt(modeProgression.opponentIndex);
        final nextArena = arenas.firstWhere(
          (item) => item.id == nextEncounter.arenaId,
          orElse: () => arenas.first,
        );
        arena.removeFromParent();
        arena = ArenaComponent(arena: nextArena);
        await add(arena);
        arenaHazards = ArenaHazardController(arena: nextArena);
      }

      final nextData = characterRoster.firstWhere(
        (character) => character.id == modeProgression.currentOpponentId,
      );
      final previousOpponent = player2;
      previousOpponent.removeFromParent();

      final nextOpponent = rules.mode == GameMode.bossChallenge
          ? BossChallenge.empoweredFighter(nextData, modeProgression.opponentIndex)
          : nextData;
      player2 = GenericFighter(
        side: FighterSide.right,
        character: nextOpponent,
      );
      await add(player2);
      matchManager.fighter2 = player2;
      inputHandler.player2 = player2;
      cpu = CombatAi(
        self: player2,
        opponent: player1,
        difficulty: modeProgression.currentDifficulty,
      );
      if (rules.mode == GameMode.bossChallenge) {
        bossRoundLabel.value = BossChallenge.encounterAt(modeProgression.opponentIndex).title;
      }
      if (rules.mode == GameMode.tournament) {
        tournamentRoundLabel.value = TournamentBracket.roundName(tournamentSize, modeProgression.opponentIndex);
      }
      if (rules.mode == GameMode.story) {
        matchManager.state = MatchState.ready;
        final chapters = StoryCampaign.chaptersFor(player1CharacterId);
        storyChapterIntro.value = chapters[modeProgression.opponentIndex];
      } else {
        matchManager.startMatch();
      }
    } finally {
      _handlingMatchEnd = false;
    }
  }

  void checkCollisions() {
    for (final hitbox in player1.hitboxes) {
      final body = player2.bodyHitbox;
      if (hitbox.isActive && body != null && body.intersects(hitbox)) {
        final targetAirborne = player2.position.y > 0.1 ||
            player2.state == FighterState.launched;
        if (player2.isAirRecovering) {
          hitbox.deactivate();
          continue;
        }
        if (player2.tryParry()) {
          unawaited(audio.play('parry'));
          player1.applyCounterStun();
          player1.takeDamage(player2.counterDamage);
          player2.gainMeter(18);
          hitbox.deactivate();
          continue;
        }
        if (!player1Juggle.canAcceptHit(targetAirborne: targetAirborne)) {
          hitbox.deactivate();
          continue;
        }
        final scaledDamage = CombatRules.scaleComboDamage(
          hitbox.damage,
          player1Combo.hits,
        );
        unawaited(audio.play(scaledDamage >= 18 ? 'heavy' : 'punch'));
        player2.takeDamage(
          scaledDamage,
          launch: hitbox.launches && !targetAirborne,
        );
        final dealtDamage = player2.lastDamageTaken;
        if (dealtDamage > 0 && !player2.isBlocking) {
          player1Juggle.registerHit(
            targetAirborne: targetAirborne,
            launches: hitbox.launches && !targetAirborne,
          );
        }
        practiceDamageDealt += rules.mode == GameMode.practice ? dealtDamage : 0;
        if (rules.mode == GameMode.practice && dealtDamage > 0 && !player2.isBlocking) {
          practiceHitsLanded++;
        }
        if (dealtDamage > 0 && !player2.isBlocking) {
          player1Combo.registerHit(dealtDamage);
          player1.confirmAttackHit();
        }
        player1.gainMeter(player2.isBlocking ? 5 : 12);
        hitbox.deactivate();
      }
    }
    for (final hitbox in player2.hitboxes) {
      final body = player1.bodyHitbox;
      if (hitbox.isActive && body != null && body.intersects(hitbox)) {
        final targetAirborne = player1.position.y > 0.1 ||
            player1.state == FighterState.launched;
        if (player1.isAirRecovering) {
          hitbox.deactivate();
          continue;
        }
        if (player1.tryParry()) {
          unawaited(audio.play('parry'));
          player2.applyCounterStun();
          player2.takeDamage(player1.counterDamage);
          player1.gainMeter(18);
          hitbox.deactivate();
          continue;
        }
        if (!player2Juggle.canAcceptHit(targetAirborne: targetAirborne)) {
          hitbox.deactivate();
          continue;
        }
        final scaledDamage = CombatRules.scaleComboDamage(
          hitbox.damage,
          player2Combo.hits,
        );
        unawaited(audio.play(scaledDamage >= 18 ? 'heavy' : 'punch'));
        player1.takeDamage(
          scaledDamage,
          launch: hitbox.launches && !targetAirborne,
        );
        final dealtDamage = player1.lastDamageTaken;
        if (dealtDamage > 0 && !player1.isBlocking) {
          player2Juggle.registerHit(
            targetAirborne: targetAirborne,
            launches: hitbox.launches && !targetAirborne,
          );
        }
        if (dealtDamage > 0 && !player1.isBlocking) {
          player2Combo.registerHit(dealtDamage);
          player2.confirmAttackHit();
        }
        player2.gainMeter(player1.isBlocking ? 5 : 12);
        hitbox.deactivate();
      }
    }
  }

  void _applyArenaHazards() {
    if (player1.position.y <= 0.2 && arenaHazards.tryHit('player1', player1.position.x)) {
      player1.takeDamage(ArenaHazardController.damage);
      player1Combo.resetCurrent();
      player1Juggle.reset();
    }
    if (player2.position.y <= 0.2 && arenaHazards.tryHit('player2', player2.position.x)) {
      player2.takeDamage(ArenaHazardController.damage);
      player2Combo.resetCurrent();
      player2Juggle.reset();
    }
  }

  String get arenaHazardStatus => arenaHazards.statusLabel;

  String get finisherStatus => finisher.statusLabel;

  /// Attempts the Player 1 finisher from keyboard or touch controls.
  bool tryPlayer1Finisher() => tryFinisher(FighterSide.left);

  bool tryFinisher(FighterSide side) {
    if (matchManager.state != MatchState.fighting || rules.mode == GameMode.practice) {
      return false;
    }
    final attacker = side == FighterSide.left ? player1 : player2;
    final defender = side == FighterSide.left ? player2 : player1;
    final characterId = side == FighterSide.left
        ? player1.character.id
        : player2.character.id;
    final distance = (attacker.position.x - defender.position.x).abs();
    final started = finisher.tryStart(
      attacker: attacker,
      defender: defender,
      characterId: characterId,
      distance: distance,
    );
    if (started) {
      unawaited(audio.play('finisher', volume: 0.95));
      final midpoint = (attacker.position.x + defender.position.x) / 2;
      camera.position = Vector3(midpoint, 3.1, 7.2);
      camera.target = Vector3(midpoint, 1, 0);
      _finisherCameraActive = true;
    }
    return started;
  }

  void _updatePracticeDummy(double dt) {
    _dummyGuardElapsed += dt;
    player2.infiniteHealth = dummyInfiniteHealth;
    player2.incomingDamageMultiplier = practiceDamageScale;
    final shouldGuard = switch (dummyGuardMode) {
      PracticeDummyGuardMode.passive => false,
      PracticeDummyGuardMode.alwaysGuard => true,
      PracticeDummyGuardMode.timedGuard => _dummyGuardElapsed % 1.6 < 0.8,
    };
    if (shouldGuard) {
      player2.block();
    } else {
      player2.unblock();
    }
  }

  /// Returns both fighters to repeatable training positions without clearing
  /// accumulated session statistics or the best combo record.
  void resetPracticeDummy() {
    if (rules.mode != GameMode.practice) return;
    player1.resetForRound(x: -3);
    player2.resetForRound(x: 3);
    player2.infiniteHealth = dummyInfiniteHealth;
    player2.incomingDamageMultiplier = practiceDamageScale;
    _dummyGuardElapsed = 0;
    player1Combo.resetCurrent();
    player2Combo.resetCurrent();
    player1Juggle.reset();
    player2Juggle.reset();
  }

  void clearPracticeStats() {
    if (rules.mode != GameMode.practice) return;
    practiceDamageDealt = 0;
    practiceHitsLanded = 0;
    practiceThrowsLanded = 0;
    player1Combo.reset();
    player2Combo.reset();
  }

  bool performPlayer1AirRecovery() {
    if (!player1.performAirRecovery()) return false;
    player1Juggle.reset();
    player1Combo.resetCurrent();
    return true;
  }

  void recordPracticeThrow() {
    if (rules.mode == GameMode.practice) practiceThrowsLanded++;
  }

  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    return inputHandler.onKeyEvent(event, keysPressed);
  }
}
